import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/domain/medication.dart';
import 'package:health_journal/domain/regimen.dart';
import 'package:health_journal/domain/reminder_plan.dart';

void main() {
  final created = DateTime.utc(2026, 11, 1);
  Medication medication({
    String id = 'fictional',
    bool archived = false,
    DateTime? startedAt,
    DateTime? stoppedAt,
    DateTime? pausedAt,
  }) => Medication(
    id: id,
    name: 'Fictional $id',
    strength: '',
    createdAt: created,
    archived: archived,
    startedAt: startedAt,
    stoppedAt: stoppedAt,
    pausedAt: pausedAt,
  );

  group('scheduleStateAt', () {
    final day = DateTime.utc(2026, 12, 10);
    final before = day.subtract(const Duration(minutes: 1));

    test('no dates means doses are scheduled', () {
      expect(medication().schedulesAt(day), isTrue);
      expect(medication().scheduleStateAt(day), MedicationScheduleState.active);
    });
    test('stop and pause apply from the start of the chosen day', () {
      final stopped = medication(stoppedAt: day);
      expect(stopped.schedulesAt(before), isTrue);
      expect(stopped.scheduleStateAt(day), MedicationScheduleState.stopped);
      final paused = medication(pausedAt: day);
      expect(paused.schedulesAt(before), isTrue);
      expect(paused.scheduleStateAt(day), MedicationScheduleState.paused);
    });
    test('a future start date defers scheduling until that day', () {
      final later = medication(startedAt: day);
      expect(later.scheduleStateAt(before), MedicationScheduleState.notStarted);
      expect(later.schedulesAt(day), isTrue);
    });
    test('archived and stopped take precedence over pause', () {
      expect(
        medication(archived: true, stoppedAt: day).scheduleStateAt(day),
        MedicationScheduleState.archived,
      );
      expect(
        medication(stoppedAt: day, pausedAt: day).scheduleStateAt(day),
        MedicationScheduleState.stopped,
      );
    });
  });

  test('reminders end at the stop or pause date and wait for the start', () {
    final now = DateTime(2026, 12, 10, 8);
    final localDay = DateTime(now.year, now.month, now.day);
    DateTime dayOffset(int days) =>
        DateTime(localDay.year, localDay.month, localDay.day + days).toUtc();
    final meds = [
      medication(id: 'active'),
      medication(id: 'stopped', stoppedAt: dayOffset(2)),
      medication(id: 'paused', pausedAt: dayOffset(1)),
      medication(id: 'later', startedAt: dayOffset(3)),
      medication(id: 'stopped-today', stoppedAt: dayOffset(0)),
    ];
    final regimens = [
      for (final m in meds)
        Regimen(
          id: 'r-${m.id}',
          medicationId: m.id,
          amount: 1,
          unit: 'tablet',
          kind: ScheduleKind.fixed,
          effectiveFrom: created,
          rules: [
            // A distinct minute per medication keeps slots from coalescing.
            ScheduleRule(
              hour: 12,
              minute: meds.indexOf(m),
              weekdays: {1, 2, 3, 4, 5, 6, 7},
            ),
          ],
        ),
    ];
    final plan = planMedicationReminders(
      now: now,
      medications: meds,
      regimens: regimens,
      enabledRegimenIds: {for (final r in regimens) r.id},
      administrations: const [],
    );
    int days(String id) => plan.where((s) => s.key.startsWith('r-$id:')).length;
    final active = days('active');
    expect(active, greaterThanOrEqualTo(7));
    expect(days('stopped'), 2); // today and tomorrow, not the stop day
    expect(days('paused'), 1); // today only
    expect(days('stopped-today'), 0);
    expect(days('later'), active - 3);
    for (final slot in plan) {
      final id = slot.key.split(':').first.substring(2);
      final owner = meds.singleWhere((m) => m.id == id);
      expect(owner.schedulesAt(slot.at), isTrue, reason: slot.key);
    }
  });
}
