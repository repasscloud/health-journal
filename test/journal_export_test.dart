import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/reports/journal_export.dart';

void main() {
  testWidgets('export buttons disable and progress shows while busy', (
    tester,
  ) async {
    final busy = ValueNotifier(false);
    addTearDown(busy.dispose);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JournalExport(
          onCsv: () => taps++,
          onPdf: () => taps++,
          onShare: () => taps++,
          busy: busy,
        ),
      ),
    );
    await tester.tap(find.text('Save PDF'));
    expect(taps, 1);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    busy.value = true;
    await tester.pump();
    expect(find.text('Preparing your file…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    for (final label in ['Save PDF', 'Share PDF', 'Choose where to save CSV']) {
      await tester.tap(find.text(label), warnIfMissed: false);
    }
    expect(taps, 1);

    busy.value = false;
    await tester.pump();
    expect(find.text('Preparing your file…'), findsNothing);
  });
}
