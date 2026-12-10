import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/environment.dart';
import 'package:health_journal/app/journal_app.dart';
import 'package:health_journal/features/about_page.dart';

void main() {
  testWidgets('About shows version, limits, urgent care and attribution', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AboutJournalPage(version: Future.value('Version 1.0.1 (9)')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Version 1.0.1 (9)'), findsOneWidget);
    expect(find.text(journalNotMedicalAdvice), findsOneWidget);
    expect(find.text(journalUrgentCare), findsOneWidget);
    await tester.scrollUntilVisible(find.text(rxTermsAttribution), 200);
    expect(find.text(rxTermsAttribution), findsOneWidget);
    await tester.scrollUntilVisible(find.text('View licences'), 200);
    await tester.tap(find.text('View licences'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('missing version channel is reported, not invented', (
    tester,
  ) async {
    const channel = MethodChannel('health_journal/app_info');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'unavailable'),
    );
    await tester.pumpWidget(const MaterialApp(home: AboutJournalPage()));
    await tester.pumpAndSettle();
    expect(find.text('Version unavailable'), findsOneWidget);
  });

  testWidgets('demo Settings links to About', (tester) async {
    await tester.pumpWidget(JournalApp(environment: AppEnvironment.demo()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    final about = find.text('About Health Journal');
    await tester.scrollUntilVisible(about, 200);
    await tester.tap(about);
    await tester.pumpAndSettle();
    expect(find.text(journalUrgentCare), findsOneWidget);
  });
}
