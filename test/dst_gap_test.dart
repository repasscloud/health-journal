import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/domain/regimen.dart';
import 'package:health_journal/domain/schedule_occurrences.dart';

void main() {
  // Australia/Sydney: clocks jump from 02:00 AEST (+10) to 03:00 AEDT (+11)
  // at 2026-10-03T16:00Z, and fall back at 2026-04-04T16:00Z.
  final springForward = DateTime.utc(2026, 10, 3, 16);
  final fallBack = DateTime.utc(2026, 4, 4, 16);
  Duration offset(DateTime instant) => Duration(
    hours: !instant.isBefore(springForward) || instant.isBefore(fallBack)
        ? 11
        : 10,
  );
  List<ScheduleOccurrence> slots(Regimen regimen, DateTime day) =>
      occurrencesForDate(
        regimen,
        day,
        offsetAt: offset,
        localize: (instant) => instant.add(offset(instant)),
      );
  Regimen daily(int hour, int minute) => Regimen(
    id: 'fictional',
    medicationId: 'fictional-medication',
    amount: 1,
    unit: 'tablet',
    kind: ScheduleKind.fixed,
    effectiveFrom: DateTime.utc(2026, 1, 1),
    rules: [
      ScheduleRule(hour: hour, minute: minute, weekdays: {1, 2, 3, 4, 5, 6, 7}),
    ],
  );

  test('a dose in the spring-forward gap moves forward by the gap', () {
    final slot = slots(daily(2, 15), DateTime.utc(2026, 10, 4)).single;
    // 02:15 does not exist; it is delivered at 03:15 AEDT.
    expect(slot.at, DateTime.utc(2026, 10, 3, 16, 15));
    expect(slot.key, 'fictional:2026-10-04:02:15');
  });

  test('times either side of the gap are unchanged', () {
    expect(
      slots(daily(1, 59), DateTime.utc(2026, 10, 4)).single.at,
      DateTime.utc(2026, 10, 3, 15, 59),
    );
    expect(
      slots(daily(3, 0), DateTime.utc(2026, 10, 4)).single.at,
      DateTime.utc(2026, 10, 3, 16),
    );
  });

  test('a repeated fall-back time uses the earlier instant once', () {
    // 02:30 happens twice on 2026-04-05: first at +11, then at +10.
    final repeated = slots(daily(2, 30), DateTime.utc(2026, 4, 5));
    expect(repeated.single.at, DateTime.utc(2026, 4, 4, 15, 30));
  });
}
