import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/environment.dart';
import 'package:health_journal/app/journal_app.dart';

void main() {
  testWidgets('dose and regimen timeline cards open their medication', (
    tester,
  ) async {
    final environment = AppEnvironment.demo();
    await tester.pumpWidget(JournalApp(environment: environment));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Timeline'));
    await tester.pumpAndSettle();
    final repo = environment.repository!;
    final dosed = repo.administrations.first.medicationId;
    final medication = repo.medications.firstWhere((m) => m.id == dosed);
    final view = find.text('View ${medication.name}');
    await tester.scrollUntilVisible(
      view,
      300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    // Bring it clear of the bottom navigation bar before tapping.
    await tester.drag(
      find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(view.first);
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == '_MedicationPage',
      ),
      findsOneWidget,
    );
    expect(find.text(medication.name), findsWidgets);
  });
}
