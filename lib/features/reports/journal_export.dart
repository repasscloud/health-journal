import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class JournalExport extends StatelessWidget {
  const JournalExport({
    super.key,
    required this.onCsv,
    required this.onPdf,
    required this.onShare,
    this.busy,
  });

  final VoidCallback onCsv, onPdf, onShare;

  /// True while a report or export is being prepared. The buttons are
  /// disabled so a second tap is not silently ignored.
  final ValueListenable<bool>? busy;

  @override
  Widget build(BuildContext context) => switch (busy) {
    null => _page(context, false),
    final busy => ValueListenableBuilder<bool>(
      valueListenable: busy,
      builder: (context, working, _) => _page(context, working),
    ),
  };

  Widget _page(BuildContext context, bool working) => Scaffold(
    appBar: AppBar(title: const Text('Reports and exports')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Exported files contain private journal records. Anyone with access to the file can read it. Choose a destination or recipient you trust.',
          ),
          if (working) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: const Text('Preparing your file…'),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            '30-day PDF report',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: working ? null : onPdf,
                child: const Text('Save PDF'),
              ),
              OutlinedButton(
                onPressed: working ? null : onShare,
                child: const Text('Share PDF'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Full journal CSV',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text('Includes journal records and revision history.'),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: working ? null : onCsv,
              child: const Text('Choose where to save CSV'),
            ),
          ),
        ],
      ),
    ),
  );
}
