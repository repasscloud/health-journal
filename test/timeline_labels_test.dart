import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/data/demo/demo_repository.dart';
import 'package:health_journal/domain/medication.dart';

void main() {
  test('timeline uses display labels and never tags plans as unconfirmed', () {
    final repo = DemoRepository(richFixture: true);
    final regimen = repo.regimens.first;
    final medication = repo.medications.firstWhere(
      (m) => m.id == regimen.medicationId,
    );
    final at = regimen.effectiveFrom.add(const Duration(days: 1, hours: 3));
    repo.recordAdministration(
      regimen.record(
        eventId: 'fictional-unconfirmed',
        medication: medication,
        status: AdministrationStatus.unknown,
        recordedAt: at,
        occurredAt: at,
      ),
    );

    final unconfirmed = repo.timeline(search: 'Unconfirmed');
    expect(unconfirmed.map((item) => item.id), ['fictional-unconfirmed']);
    for (final plan in repo.timeline().where((i) => i.type == 'schedule')) {
      expect(plan.text, isNot(contains('nconfirmed')));
      expect(plan.text, isNot(contains('.0 ')));
    }
    expect(repo.timeline(search: 'unknown'), isEmpty);
  });
}
