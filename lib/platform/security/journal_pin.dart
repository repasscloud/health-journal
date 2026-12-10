import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../core/installation_key.dart';

/// Time since boot, which the user cannot change, and which boot it is.
typedef MonotonicReading = ({int boot, int elapsedMs});

/// The app PIN gates the local UI. Its verifier and retry state are protected by
/// the platform key store and are independent of the journal encryption key.
///
/// Retry delays are measured on the monotonic clock while the device stays
/// on the same boot, so changing the wall clock neither skips nor extends a
/// wait. After a reboot, or without a monotonic clock, the wall clock is
/// used, and a wait is never longer than the delay for the failure count,
/// so setting the clock back cannot lock the person out.
final class JournalPin {
  JournalPin(
    this._store, {
    DateTime Function()? clock,
    Future<MonotonicReading?> Function()? monotonic,
  }) : _clock = clock ?? DateTime.now,
       _monotonic = monotonic ?? _noMonotonic;

  static Future<MonotonicReading?> _noMonotonic() async => null;

  final InstallationKeyStore _store;
  final DateTime Function() _clock;
  final Future<MonotonicReading?> Function() _monotonic;

  static const maxFailures = 11;

  /// 0 s for the first two failures, then 2, 4, 8 … 256 and finally 300 s.
  static int delaySeconds(int failures) =>
      failures < 3 ? 0 : min(300, 1 << (failures - 2));
  Future<void> _pending = Future.value();

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  static final _digits = RegExp(r'^[0-9]{6,12}$');
  static bool isValid(String pin) => _digits.hasMatch(pin);

  Future<bool> isEnabled() => _serialize(() async => (await _read()) != null);

  Future<bool> configure({required String current, required String next}) =>
      _serialize(() async {
        if (next.isNotEmpty && !isValid(next)) {
          throw ArgumentError('Use 6 to 12 digits.');
        }
        if (await _read() != null && !await _verify(current)) return false;
        if (next.isEmpty) {
          await _store.write('disabled-v1');
        } else {
          final random = Random.secure();
          final salt = Uint8List.fromList(
            List.generate(16, (_) => random.nextInt(256)),
          );
          final digest = await _derive(next, salt);
          await _write(_PinState(salt, digest, 0, 0));
        }
        return true;
      });

  Future<bool> verify(String pin) => _serialize(() => _verify(pin));

  /// How long until another attempt is accepted; zero when one is.
  Future<Duration> retryWait() => _serialize(() async {
    final state = await _read();
    if (state == null) return Duration.zero;
    return Duration(milliseconds: await _remaining(state));
  });

  Future<int> _remaining(_PinState state) async {
    if (state.retryAt == 0) return 0;
    final wall = _clock().millisecondsSinceEpoch;
    final now = await _monotonic();
    final sameBoot =
        now != null && state.boot == now.boot && state.retryElapsed != null;
    final cap = delaySeconds(state.failures) * 1000;
    final raw = sameBoot
        ? state.retryElapsed! - now.elapsedMs
        : state.retryAt - wall;
    if (raw > cap) {
      // The wall clock went back. Restart the wait from now, once, rather
      // than waiting out the clock change.
      await _write(await _withRetry(state, state.failures, cap ~/ 1000));
      return cap;
    }
    return max(0, raw);
  }

  Future<_PinState> _withRetry(_PinState state, int failures, int delay) async {
    if (delay == 0) return _PinState(state.salt, state.digest, failures, 0);
    final now = await _monotonic();
    return _PinState(
      state.salt,
      state.digest,
      failures,
      _clock().millisecondsSinceEpoch + delay * 1000,
      boot: now?.boot,
      retryElapsed: now == null ? null : now.elapsedMs + delay * 1000,
    );
  }

  Future<bool> _verify(String pin) async {
    final state = await _read();
    if (state == null) return false;
    if (await _remaining(state) > 0) return false;
    final matches =
        isValid(pin) &&
        Mac(await _derive(pin, state.salt)) == Mac(state.digest);
    final failures = matches ? 0 : min(state.failures + 1, maxFailures);
    // Persist retry state before releasing the UI, including across restarts.
    await _write(await _withRetry(state, failures, delaySeconds(failures)));
    return matches;
  }

  static Future<List<int>> _derive(String pin, List<int> salt) =>
      Isolate.run(() async {
        final key = await Argon2id(
          parallelism: 1,
          memory: 19456,
          iterations: 2,
          hashLength: 32,
        ).deriveKeyFromPassword(password: pin, nonce: salt);
        try {
          return List<int>.of(await key.extractBytes());
        } finally {
          key.destroy();
        }
      });

  Future<_PinState?> _read() async {
    final value = await _store.read();
    if (value == null || value == 'disabled-v1') return null;
    switch (jsonDecode(value)) {
      case [1, String salt, String digest, int failures, int retryAt]:
        return _validate(
          _PinState(
            base64Decode(salt),
            base64Decode(digest),
            failures,
            retryAt,
          ),
        );
      case [
        2,
        String salt,
        String digest,
        int failures,
        int retryAt,
        int? boot,
        int? retryElapsed,
      ]:
        return _validate(
          _PinState(
            base64Decode(salt),
            base64Decode(digest),
            failures,
            retryAt,
            boot: boot,
            retryElapsed: retryElapsed,
          ),
        );
    }
    throw const FormatException('Invalid PIN settings.');
  }

  _PinState _validate(_PinState state) {
    if (state.salt.length != 16 ||
        state.digest.length != 32 ||
        state.failures < 0 ||
        state.failures > maxFailures ||
        state.retryAt < 0) {
      throw const FormatException('Invalid PIN settings.');
    }
    return state;
  }

  Future<void> _write(_PinState state) => _store.write(
    jsonEncode([
      2,
      base64Encode(state.salt),
      base64Encode(state.digest),
      state.failures,
      state.retryAt,
      state.boot,
      state.retryElapsed,
    ]),
  );
}

final class _PinState {
  const _PinState(
    this.salt,
    this.digest,
    this.failures,
    this.retryAt, {
    this.boot,
    this.retryElapsed,
  });
  final List<int> salt, digest;
  final int failures, retryAt;

  /// Boot count and monotonic deadline when the wait was set, if known.
  final int? boot, retryElapsed;
}
