import 'package:flutter/material.dart';

import '../core/journal_open_failure.dart';
import 'security_pin_form.dart';

/// Recovery screen shown when the protected journal cannot be opened.
/// Nothing here deletes data without a typed ERASE confirmation.
class JournalUnavailable extends StatefulWidget {
  const JournalUnavailable({
    super.key,
    required this.failure,
    required this.onRetry,
    required this.onErase,
  });

  final JournalOpenFailure failure;
  final VoidCallback onRetry;

  /// Starts the platform erase. Returns true when the platform accepted it.
  final Future<bool> Function() onErase;

  /// Erasing cannot help when a newer app version wrote the journal.
  static bool offersErase(JournalOpenFailure failure) =>
      failure != JournalOpenFailure.unsupportedSchema;

  static String explanation(JournalOpenFailure failure) => switch (failure) {
    JournalOpenFailure.keyStoreUnavailable => 'Android secure storage could not read the key that protects your journal. Your records have not been changed. Make sure your phone is unlocked and try again, then restart your phone if it keeps happening. If it still happens after a restart, the stored key may be damaged; a portable backup is then the way to recover your records.',
    JournalOpenFailure.keyMissing => 'This phone no longer holds the key needed to read your journal. Your encrypted records have not been changed, but they cannot be read without that key.',
    JournalOpenFailure.keyUnreadable => 'The stored key that protects your journal is damaged. Your encrypted records have not been changed, but they cannot be read without that key.',
    JournalOpenFailure.journalMissing => 'The main journal file is missing, but recovery files remain on this phone. Nothing has been deleted.',
    JournalOpenFailure.unsupportedSchema => 'This journal was saved by a newer version of Health Journal. Update the app, then try again. Your records have not been changed.',
    JournalOpenFailure.validationFailed => 'The journal did not pass its integrity check. Your records have not been changed.',
    JournalOpenFailure.lockSettingsUnreadable => 'Your app lock settings could not be read. Your journal has not been changed.',
    JournalOpenFailure.unknown => 'The encrypted journal could not be opened. Your records have not been changed. Make sure your phone is unlocked and try again.',
  };

  @override
  State<JournalUnavailable> createState() => _JournalUnavailableState();
}

class _JournalUnavailableState extends State<JournalUnavailable> {
  bool _busy = false;
  String? _error;

  Future<void> _erase() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    if (await confirmJournalErase(context)) {
      try {
        if (await widget.onErase()) return; // Android closes the app.
      } catch (_) {
        // The journal is left untouched when the reset cannot start.
      }
      if (!mounted) return;
      _error = 'Could not erase app data. Try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final erase = JournalUnavailable.offersErase(widget.failure);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Journal unavailable',
            style: theme.textTheme.headlineSmall,
          ),
        ),
        Text(JournalUnavailable.explanation(widget.failure)),
        FilledButton(
          onPressed: _busy ? null : widget.onRetry,
          child: const Text('Try again'),
        ),
        if (erase) ...[
          const Text(
            'If this keeps happening and you have a portable backup, you can erase this phone\'s journal, then choose "Restore existing backup" when the app reopens. Erasing is permanent: records not in a backup cannot be recovered.',
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            onPressed: _busy ? null : _erase,
            child: const Text('Erase and start over'),
          ),
        ],
        if (_error case final error?)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }
}
