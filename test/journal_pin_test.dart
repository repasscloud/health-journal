import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/platform/security/journal_pin.dart';

import 'installation_key_test.dart' show MemoryKeyStore;

void main() {
  test(
    'PIN is optional, salted, throttled across restart and required to disable',
    () async {
      final store = MemoryKeyStore();
      var now = DateTime.utc(2026, 11, 19);
      var pin = JournalPin(store, clock: () => now);
      expect(await pin.isEnabled(), isFalse);
      await expectLater(
        pin.configure(current: '', next: '12'),
        throwsArgumentError,
      );
      expect(await pin.configure(current: '', next: '121234'), isTrue);
      final initialVerifier = store.value;
      expect(initialVerifier, isNot(contains('121234')));
      expect(await pin.configure(current: '121234', next: '121234'), isTrue);
      expect(store.value, isNot(initialVerifier));

      expect(await pin.configure(current: '111111', next: ''), isFalse);
      expect(await Future.wait([pin.verify('111111'), pin.verify('111111')]), [
        false,
        false,
      ]);
      pin = JournalPin(store, clock: () => now);
      expect(await pin.isEnabled(), isTrue);
      expect(await pin.verify('121234'), isFalse);
      now = now.add(const Duration(seconds: 3));
      expect(await pin.verify('121234'), isTrue);
      expect(await pin.configure(current: '121234', next: ''), isTrue);
      expect(await pin.isEnabled(), isFalse);
    },
  );

  test('corrupt settings fail closed', () async {
    final store = MemoryKeyStore()..value = '[2, "unknown"]';
    await expectLater(JournalPin(store).isEnabled(), throwsFormatException);
  });

  group('retry delays resist clock changes', () {
    late MemoryKeyStore store;
    late DateTime wall;
    late MonotonicReading? mono;
    JournalPin pin() =>
        JournalPin(store, clock: () => wall, monotonic: () async => mono);
    Future<void> fail(JournalPin p, int times) async {
      for (var i = 0; i < times; i++) {
        expect(await p.verify('000000'), isFalse);
      }
    }

    setUp(() async {
      store = MemoryKeyStore();
      wall = DateTime.utc(2026, 12, 10, 9);
      mono = (boot: 7, elapsedMs: 1000000);
      expect(await pin().configure(current: '', next: '121234'), isTrue);
    });

    test('delays reach 300 seconds', () {
      expect(
        [
          for (var f = 0; f <= JournalPin.maxFailures; f++)
            JournalPin.delaySeconds(f),
        ],
        [0, 0, 0, 2, 4, 8, 16, 32, 64, 128, 256, 300],
      );
    });

    test(
      'moving the clock forward does not skip a wait on the same boot',
      () async {
        final p = pin();
        await fail(p, 3); // 2 s wait
        wall = wall.add(const Duration(days: 1));
        expect(await p.retryWait(), const Duration(seconds: 2));
        expect(await p.verify('121234'), isFalse);
        mono = (boot: 7, elapsedMs: mono!.elapsedMs + 2000);
        expect(await p.retryWait(), Duration.zero);
        expect(await p.verify('121234'), isTrue);
      },
    );

    test('moving the clock back never extends a wait past its delay', () async {
      mono = null; // wall clock only
      final p = pin();
      await fail(p, 3);
      wall = wall.subtract(const Duration(days: 30));
      expect(await p.retryWait(), const Duration(seconds: 2));
      wall = wall.add(const Duration(seconds: 2));
      expect(await p.retryWait(), Duration.zero);
      expect(await p.verify('121234'), isTrue);
    });

    test('after a reboot the wall-clock deadline applies', () async {
      final p = pin();
      await fail(p, 3); // 2 s wait
      // A new boot: the old monotonic deadline means nothing now.
      mono = (boot: 8, elapsedMs: 5000);
      expect(await p.retryWait(), const Duration(seconds: 2));
      wall = wall.add(const Duration(seconds: 2));
      expect(await p.verify('121234'), isTrue);
    });

    test('version 1 retry state still reads', () async {
      final legacy = MemoryKeyStore();
      expect(
        await JournalPin(legacy).configure(current: '', next: '121234'),
        isTrue,
      );
      final fields = (jsonDecode(legacy.value!) as List).sublist(1, 4);
      legacy.value = jsonEncode([1, ...fields, 0]);
      expect(await JournalPin(legacy).verify('121234'), isTrue);
    });
  });
}
