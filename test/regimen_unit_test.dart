import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/environment.dart';
import 'package:health_journal/app/journal_app.dart';
import 'package:health_journal/domain/medication.dart';
import 'package:health_journal/domain/regimen.dart';
import 'package:health_journal/features/medications/regimen_validation.dart';

void main() {
  testWidgets('a medication with form "Other" can get a regimen', (
    tester,
  ) async {
    final environment = AppEnvironment.demo(richFixture: false);
    final repo = environment.repository!;
    final sample = repo.medications.single;
    repo.saveMedication(
      Medication(
        id: sample.id,
        name: sample.name,
        strength: sample.strength,
        form: 'Other',
        createdAt: sample.createdAt,
        updatedAt: sample.updatedAt.add(const Duration(seconds: 1)),
      ),
    );
    await tester.pumpWidget(JournalApp(environment: environment));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(sample.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add regimen'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dose amount (not strength)'),
      '1',
    );
    final unitField = find.widgetWithText(TextFormField, 'Dose unit');
    expect(unitField, findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the unit for each dose.'), findsOneWidget);
    expect(repo.regimens, isEmpty);
    await tester.enterText(unitField, ' sachet ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.regimens.single.unit, 'sachet');
  });

  testWidgets('a rejected regimen explains why and is announced', (
    tester,
  ) async {
    final environment = AppEnvironment.demo(richFixture: false);
    final repo = environment.repository!;
    final sample = repo.medications.single;
    repo.addRegimen(
      Regimen(
        id: 'fictional-open-plan',
        medicationId: sample.id,
        amount: 1,
        unit: 'tablet',
        kind: ScheduleKind.prn,
        effectiveFrom: DateTime.utc(2020),
      ),
    );
    await tester.pumpWidget(JournalApp(environment: environment));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(sample.name));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add regimen'));
    await tester.tap(find.text('Add regimen'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dose amount (not strength)'),
      '1',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final message = find.textContaining(
      'already has a regimen for these dates',
    );
    expect(message, findsOneWidget);
    expect(
      find.ancestor(
        of: message,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.liveRegion == true,
        ),
      ),
      findsOneWidget,
    );
    expect(repo.regimens, hasLength(1));
  });

  test('regimen validation errors name what to fix', () {
    String explain(void Function() build) {
      try {
        build();
      } on ArgumentError catch (error) {
        return regimenInputError(error);
      }
      fail('expected an ArgumentError');
    }

    Regimen regimen({
      ScheduleKind kind = ScheduleKind.fixed,
      List<ScheduleRule> rules = const [],
    }) => Regimen(
      id: 'fictional',
      medicationId: 'fictional-medication',
      amount: 1,
      unit: 'tablet',
      kind: kind,
      effectiveFrom: DateTime.utc(2026),
      rules: rules,
    );

    final daily = ScheduleRule(hour: 8, minute: 0, weekdays: {1, 2, 3});
    expect(explain(() => regimen(rules: [daily, daily])), contains('repeat'));
    expect(explain(() => regimen()), contains('Add at least one dose time'));
    expect(
      explain(() => ScheduleRule(hour: 8, minute: 0, weekdays: {})),
      contains('weekday'),
    );
  });
}
