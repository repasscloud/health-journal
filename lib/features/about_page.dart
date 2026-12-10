import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shown wherever the app states its limits. Kept in one place so the
/// first-run screen, About page and reports use the same wording.
const journalNotMedicalAdvice =
    'Health Journal is a personal record of what you enter. It is not a '
    'medical device. It does not diagnose, treat or recommend changes to '
    'medicines. Reminders can be delayed and never confirm that a dose was '
    'taken. Talk to a doctor, pharmacist or other health professional about '
    'your health and medicines.';

const journalUrgentCare =
    'In an emergency, call your local emergency number (000 in Australia) or '
    'go to the nearest emergency department. Do not use this app for urgent '
    'care.';

const rxTermsAttribution =
    'This product uses publicly available data from the U.S. National Library '
    'of Medicine (NLM), National Institutes of Health, Department of Health and '
    'Human Services; NLM is not responsible for the product and does not '
    'endorse or recommend this or any other product.';

const rxTermsLicence =
    'Open Database License 1.0\n'
    'https://opendatacommons.org/licenses/odbl/1-0/\n\n'
    'https://github.com/repasscloud/health-journal/tree/main/assets/rxterms';

/// Reads "versionName (versionCode)" from the Android build. Other builds
/// report what they are instead of inventing a version.
Future<String> journalAppVersion() async {
  if (kIsWeb) return 'Web demo';
  try {
    return await const MethodChannel('health_journal/app_info')
            .invokeMethod<String>('version') ??
        'Version unavailable';
  } on Exception {
    return 'Version unavailable';
  }
}

class AboutJournalPage extends StatefulWidget {
  const AboutJournalPage({super.key, this.version});

  /// Injected for tests; defaults to [journalAppVersion].
  final Future<String>? version;

  @override
  State<AboutJournalPage> createState() => _AboutJournalPageState();
}

class _AboutJournalPageState extends State<AboutJournalPage> {
  late final Future<String> versionFuture =
      widget.version ?? journalAppVersion();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('About Health Journal')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Health Journal', style: theme.textTheme.headlineSmall),
            FutureBuilder<String>(
              future: versionFuture,
              builder: (context, snapshot) =>
                  Text(snapshot.data ?? 'Checking version…'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Free, private and offline. No accounts, advertising or '
              'tracking. Published by RePass Cloud Pty Ltd.',
            ),
            heading('Important'),
            const Text(journalNotMedicalAdvice),
            const SizedBox(height: 12),
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  journalUrgentCare,
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
              ),
            ),
            heading('Medication catalogue'),
            const Text(
              'Medication search uses RxTerms, a U.S. catalogue. You can '
              'always enter any medication manually.',
            ),
            const SizedBox(height: 8),
            const Text(rxTermsAttribution),
            const SizedBox(height: 8),
            const SelectableText(rxTermsLicence),
            heading('Open-source software'),
            Align(
              alignment: Alignment.centerLeft,
              child: FutureBuilder<String>(
                future: versionFuture,
                builder: (context, snapshot) => OutlinedButton.icon(
                  icon: const Icon(Icons.article_outlined),
                  label: const Text('View licences'),
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: 'Health Journal',
                    applicationVersion: snapshot.data,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const SelectableText(
              'Source code: https://github.com/repasscloud/health-journal',
            ),
          ],
        ),
      ),
    );
  }
}
