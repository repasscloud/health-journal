import 'package:flutter/services.dart';

import 'journal_pin.dart';

const _channel = MethodChannel('health_journal/monotonic_clock');

/// Android boot count and `SystemClock.elapsedRealtime()`. Null where the
/// platform does not provide them; callers then fall back to the wall clock.
Future<MonotonicReading?> readMonotonicClock() async {
  try {
    final values = await _channel.invokeListMethod<int>('read');
    if (values case [final boot, final elapsedMs] when boot >= 0) {
      return (boot: boot, elapsedMs: elapsedMs);
    }
  } on PlatformException {
    // Fall through to the wall clock.
  } on MissingPluginException {
    // Not registered on this platform.
  }
  return null;
}
