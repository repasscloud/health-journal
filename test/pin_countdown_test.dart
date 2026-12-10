import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/security_pin_form.dart';

void main() {
  testWidgets('a throttled PIN shows a countdown and blocks unlock', (
    tester,
  ) async {
    var wait = Duration.zero;
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: JournalPinForm(
          enabled: true,
          unlock: true,
          onSubmit: (_, _) async {
            attempts++;
            wait = const Duration(seconds: 2);
            return false;
          },
          retryWait: () async => wait,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '000000');
    await tester.tap(find.text('Unlock'));
    await tester.pump();
    await tester.pump();
    expect(
      find.text('Too many incorrect attempts. Try again in 2 seconds.'),
      findsOneWidget,
    );
    final unlock = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Unlock'),
    );
    expect(unlock.onPressed, isNull);

    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Too many incorrect attempts. Try again in 1 second.'),
      findsOneWidget,
    );
    wait = Duration.zero;
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Try again in'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Unlock'))
          .onPressed,
      isNotNull,
    );
    expect(attempts, 1);
  });

  testWidgets('a wait from before a relock applies when the form opens', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: JournalPinForm(
          enabled: true,
          unlock: true,
          onSubmit: (_, _) async => false,
          retryWait: () async => const Duration(seconds: 30),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Try again in 30 seconds'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
  });
}
