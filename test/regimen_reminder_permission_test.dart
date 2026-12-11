import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/environment.dart';
import 'package:health_journal/app/journal_app.dart';
import 'package:health_journal/features/reminder_settings.dart';

void main() {
  Future<List<String>> openScheduledRegimen(
    WidgetTester tester, {
    required bool enabled,
    required bool grantOnRequest,
  }) async {
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(journalRemindersChannel, (call) async {
      calls.add(call.method);
      return switch (call.method) {
        'enabled' => enabled,
        'request' => grantOnRequest,
        _ => null,
      };
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(journalRemindersChannel, null),
    );
    final environment = AppEnvironment.demo(richFixture: false);
    final sample = environment.repository!.medications.single;
    await tester.pumpWidget(
      JournalApp(
        environment: environment,
        reminderSettings: (_) => const SizedBox(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(sample.name));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add regimen'));
    await tester.tap(find.text('Add regimen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('As needed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scheduled').last);
    await tester.pumpAndSettle();
    calls.clear();
    await tester.ensureVisible(find.text('Local reminders'));
    await tester.tap(find.text('Local reminders'));
    await tester.pumpAndSettle();
    return calls;
  }

  testWidgets('turning reminders on with notifications allowed asks nothing', (
    tester,
  ) async {
    final calls = await openScheduledRegimen(
      tester,
      enabled: true,
      grantOnRequest: false,
    );
    expect(calls, ['enabled']);
    expect(find.text(reminderPermissionWarning), findsNothing);
  });

  testWidgets('turning reminders on requests notification permission', (
    tester,
  ) async {
    final calls = await openScheduledRegimen(
      tester,
      enabled: false,
      grantOnRequest: true,
    );
    expect(calls, ['enabled', 'request']);
    expect(find.text(reminderPermissionWarning), findsNothing);
  });

  testWidgets('denied permission keeps the switch on and explains why', (
    tester,
  ) async {
    final calls = await openScheduledRegimen(
      tester,
      enabled: false,
      grantOnRequest: false,
    );
    expect(calls, ['enabled', 'request']);
    expect(find.text(reminderPermissionWarning), findsOneWidget);
    final reminderSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Local reminders'),
    );
    expect(reminderSwitch.value, isTrue);

    // Turning reminders off hides the warning and asks nothing further.
    await tester.tap(find.text('Local reminders'));
    await tester.pumpAndSettle();
    expect(find.text(reminderPermissionWarning), findsNothing);
  });
}
