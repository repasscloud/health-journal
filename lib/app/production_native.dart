import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/journal_open_failure.dart';
import '../data/repositories/native_journal_repository.dart';
import '../data/schema/journal_database.dart';
import '../domain/reminder_plan.dart';
import '../features/about_page.dart';
import '../features/backup/backup_page.dart';
import '../features/journal_unavailable.dart';
import '../features/reminder_settings.dart';
import '../features/reports/journal_csv.dart';
import '../features/reports/journal_export.dart';
import '../features/reports/journal_pdf.dart';
import '../features/security_pin_form.dart';
import '../platform/backup/journal_backup.dart';
import '../platform/security/journal_pin.dart';
import '../platform/security/monotonic_clock.dart';
import '../platform/security/native_store.dart';
import '../platform/security/secure_installation_key_store.dart';
import 'environment.dart';
import 'journal_app.dart';
import 'journal_theme.dart';

// Android hardware evidence is recorded in IMPLEMENTATION_STATUS.md.
// iOS requires its own physical-device evidence before enabling setup.
Widget productionApp() => Platform.isAndroid
    ? const AndroidJournal()
    : const JournalApp(environment: AppEnvironment.nativePending());

/// Native error code when a saved document does not read back byte-for-byte.
const unverifiedDocument = 'document_unverified';

class AndroidJournal extends StatefulWidget {
  const AndroidJournal({super.key});

  @override
  State<AndroidJournal> createState() => _AndroidJournalState();
}

class _AndroidJournalState extends State<AndroidJournal>
    with WidgetsBindingObserver {
  static const _documents = MethodChannel('health_journal/documents');
  static const _biometrics = MethodChannel('health_journal/biometrics');
  final _biometricStatus = ValueNotifier((available: false, enabled: false));
  static const _appReset = MethodChannel('health_journal/app_reset');
  static const _backup = JournalBackup();
  bool _backupBusy = false, _backupOpen = false;
  var _journalNavigator = GlobalKey<NavigatorState>();
  final _backupView =
      ValueNotifier<({bool busy, bool hasArchive, String? message})>((
        busy: false,
        hasArchive: false,
        message: null,
      ));
  Uint8List? _backupBytes;
  String? _backupMessage;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  final _exporting = ValueNotifier(false);
  String? _exportResult;
  final _pin = JournalPin(
    const SecureInstallationKeyStore.journalPin(),
    monotonic: readMonotonicClock,
  );
  Timer? _idle, _reminderRefresh;
  bool _pinEnabled = false;
  bool _locked = false;
  int _lockEpoch = 0;
  JournalDatabase? _database;
  NativeJournalRepository? _repository;
  bool _busy = true;
  bool _failed = false;
  JournalOpenFailure _failure = JournalOpenFailure.unknown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKey);
    journalRemindersChannel.setMethodCallHandler((call) async {
      if (call.method != 'clockChanged') throw MissingPluginException();
      _queueReminders();
    });
    unawaited(_checkPin());
  }

  Future<void> _checkPin() async {
    await _prepare(() async {
      try {
        _pinEnabled = await _pin.isEnabled();
      } on FormatException {
        throw JournalOpenException(
          JournalOpenFailure.lockSettingsUnreadable,
          'App lock settings are unreadable. The journal was not changed.',
        );
      } on Exception {
        throw JournalOpenException(
          JournalOpenFailure.keyStoreUnavailable,
          'App lock settings could not be read. The journal was not changed.',
        );
      }
      _locked = _pinEnabled;
      await _refreshBiometrics();
      if (!_locked) await _openDatabase();
    });
  }

  bool _onKey(KeyEvent event) {
    _resetIdle();
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _queueReminders();
      unawaited(_refreshBiometrics());
    }
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _lock();
    }
  }

  Widget _backupPage(BuildContext context) {
    _backupOpen = true;
    return ValueListenableBuilder(
      valueListenable: _backupView,
      builder: (context, view, _) => BackupPage(
        populated: _repository != null,
        busy: view.busy,
        hasArchive: view.hasArchive,
        message: view.message,
        onClose: () {
          _backupOpen = false;
          _discardBackup();
        },
        onPick: _pickBackup,
        onDiscard: _discardBackup,
        onCreate: _createBackup,
        onInspect: _inspectBackup,
        onRestore: _restoreBackup,
      ),
    );
  }

  void _refreshBackup() {
    _backupView.value = (
      busy: _backupBusy,
      hasArchive: _backupBytes != null,
      message: _backupMessage,
    );
  }

  void _discardBackup() {
    _backupBytes = null;
    _backupMessage = null;
    _refreshBackup();
  }

  Future<void> _pickBackup() async {
    if (_backupBusy || _locked) return;
    _backupBusy = true;
    _backupMessage = null;
    _refreshBackup();
    try {
      final bytes = await _documents.invokeMethod<Uint8List>('openBackup');
      if (!mounted) return;
      // Platform replies may expose a read-only view. The archive is ciphertext.
      _backupBytes = bytes;
    } catch (_) {
      _backupMessage = 'Could not read the chosen backup.';
    } finally {
      _backupBusy = false;
      if (mounted) _refreshBackup();
    }
  }

  Future<JournalBackupPreview> _inspectBackup(String password) async {
    final bytes = _backupBytes;
    if (_locked || _backupBusy || bytes == null) {
      throw StateError('No backup can be opened.');
    }
    _backupBusy = true;
    _backupMessage = null;
    _refreshBackup();
    try {
      return await _backup.inspect(bytes, password);
    } finally {
      _backupBusy = false;
      if (mounted) _refreshBackup();
    }
  }

  Future<void> _createBackup(String password) async {
    final db = _database;
    if (_locked || _backupBusy || db == null) return;
    _backupBusy = true;
    _backupMessage = null;
    _refreshBackup();
    Uint8List? bytes;
    try {
      await _repository?.pendingWrites;
      bytes = await _backup.create(db, password);
      if (!mounted || _locked) return;
      final saved = await _documents.invokeMethod<bool>('saveBackup', bytes);
      if (saved == true) {
        _backupMessage = 'Backup saved to the chosen location and checked.';
      }
    } on PlatformException catch (error) {
      _backupMessage = error.code == unverifiedDocument
          ? 'The backup file did not save correctly and may be incomplete. Save it again with a new file name and keep your previous backup.'
          : 'Could not save the backup.';
    } catch (_) {
      _backupMessage = 'Could not save the backup.';
    } finally {
      bytes?.fillRange(0, bytes.length, 0);
      _backupBusy = false;
      if (mounted) _refreshBackup();
    }
  }

  Future<void> _restoreBackup(
    JournalBackupPreview preview,
    bool replaceConfirmed,
  ) async {
    final db = _database;
    if (_locked || _backupBusy || db == null) return;
    _backupBusy = true;
    _backupMessage = null;
    _refreshBackup();
    var committed = false;
    try {
      await _repository?.pendingWrites;
      if (!mounted || _locked) return;
      await _backup.restoreInto(
        db,
        preview,
        replaceConfirmed: replaceConfirmed,
      );
      committed = true;
      final repository = await NativeJournalRepository.load(db);
      if (!mounted) return;
      setState(() {
        _repository = repository;
        _journalNavigator = GlobalKey<NavigatorState>();
        _exportResult = 'Journal restored.';
        _backupOpen = false;
        _backupBytes = null;
      });
      _queueReminders();
      _showExportResult();
    } catch (_) {
      if (committed) {
        if (mounted) {
          setState(() {
            _repository = null;
            _database = null;
            _failed = true;
            _failure = JournalOpenFailure.unknown;
            _backupOpen = false;
            _backupBytes = null;
          });
          await db.close();
        }
      } else {
        _backupMessage =
            'Could not restore the backup. The current journal is unchanged.';
      }
    } finally {
      _backupBusy = false;
      if (mounted) _refreshBackup();
    }
  }

  Future<void> _exportDocument(String method) async {
    final repository = _repository;
    if (_exporting.value || _locked || repository == null) return;
    _exporting.value = true;
    final csv = method == 'saveCsv';
    final format = csv ? 'CSV' : 'PDF';
    final share = method == 'sharePdf';
    Uint8List? bytes;
    try {
      bytes = csv
          ? journalCsv(repository)
          : await journalPdf(repository, generatedAt: DateTime.now());
      if (!mounted || _locked || repository != _repository) return;
      final accepted = await _documents.invokeMethod<bool>(method, bytes);
      _exportResult = accepted == true && !share
          ? '$format saved to the chosen location.'
          : null;
    } on PlatformException catch (error) {
      _exportResult = share
          ? 'Could not open Android sharing for the PDF.'
          : error.code == unverifiedDocument
          ? 'The $format did not save correctly. Save it again with a new file name.'
          : 'Could not save the $format to the chosen location.';
    } catch (_) {
      _exportResult = share
          ? 'Could not open Android sharing for the PDF.'
          : 'Could not save the $format to the chosen location.';
    } finally {
      bytes?.fillRange(0, bytes.length, 0);
      if (mounted) _exporting.value = false;
      _showExportResult();
    }
  }

  void _showExportResult() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final result = _exportResult;
      final messenger = _messenger.currentState;
      if (!mounted || _locked || result == null || messenger == null) return;
      _exportResult = null;
      messenger.showSnackBar(SnackBar(content: Text(result)));
    });
  }

  void _queueReminders() {
    _reminderRefresh?.cancel();
    if (!mounted || _repository == null) return;
    _reminderRefresh = Timer(const Duration(milliseconds: 250), () async {
      final repository = _repository;
      if (!mounted || repository == null) return;
      final plan = planMedicationReminders(
        now: DateTime.now(),
        medications: repository.medications,
        regimens: repository.regimens,
        enabledRegimenIds: {
          for (final regimen in repository.regimens)
            if (regimen.reminderEnabled) regimen.id,
        },
        administrations: repository.administrations,
      );
      try {
        await journalRemindersChannel.invokeMethod<void>('replace', [
          for (final slot in plan) slot.at.millisecondsSinceEpoch,
        ]);
      } on PlatformException {
        // System scheduling is best effort. The next resume or edit retries.
      }
    });
  }

  void _lock() {
    if (!_pinEnabled || !mounted) return;
    _lockEpoch++;
    _idle?.cancel();
    if (!_locked) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _locked = true);
    }
  }

  void _resetIdle() {
    if (!_pinEnabled || _locked) return;
    _idle?.cancel();
    _idle = Timer(const Duration(minutes: 5), _lock);
  }

  Future<void> _refreshBiometrics() async {
    try {
      final status = await _biometrics.invokeMapMethod<String, bool>('status');
      if (mounted) {
        _biometricStatus.value = (
          available: status?['available'] == true,
          enabled: status?['enabled'] == true,
        );
      }
    } on Exception {
      if (mounted) _biometricStatus.value = (available: false, enabled: false);
    }
  }

  Future<bool> _unlock(String current, String _) =>
      _verifyUnlock(() => _pin.verify(current));

  Future<bool> _unlockBiometrics() => _verifyUnlock(() async {
    final verified = await _biometrics.invokeMethod<bool>('authenticate');
    await _refreshBiometrics();
    return verified == true;
  });

  Future<bool> _configureBiometrics(String current) async {
    if (_locked || !_pinEnabled) return false;
    final epoch = _lockEpoch;
    if (!await _pin.verify(current) || !mounted || epoch != _lockEpoch) {
      return false;
    }
    final method = _biometricStatus.value.enabled ? 'disable' : 'enable';
    final success = await _biometrics.invokeMethod<bool>(method) == true;
    await _refreshBiometrics();
    return success && mounted && epoch == _lockEpoch;
  }

  Future<bool> _verifyUnlock(Future<bool> Function() authenticate) async {
    final epoch = _lockEpoch;
    if (!_locked ||
        !await authenticate() ||
        !mounted ||
        epoch != _lockEpoch ||
        !_locked) {
      return false;
    }
    setState(() {
      _locked = false;
      _failed = false;
      _busy = _database == null;
    });
    if (_database == null) await _prepare(_openDatabase);
    _resetIdle();
    if (_backupOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _locked || !_backupOpen) return;
        _journalNavigator.currentState?.push<void>(
          MaterialPageRoute(builder: _backupPage),
        );
      });
    }
    _showExportResult();
    return true;
  }

  Future<bool> _eraseFromSettings(String current) async {
    if (_locked || _repository == null) return false;
    final epoch = _lockEpoch;
    if (_pinEnabled && !await _pin.verify(current)) return false;
    if (!mounted ||
        _locked ||
        epoch != _lockEpoch ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return false;
    }
    return await _appReset.invokeMethod<bool>('eraseAppData') == true;
  }

  Future<bool> _configurePin(String current, String next) async {
    // A newly configured PIN must never reactivate a prior biometric choice.
    if (!_pinEnabled &&
        await _biometrics.invokeMethod<bool>('disable') != true) {
      return false;
    }
    if (!await _pin.configure(current: current, next: next)) return false;
    if (next.isEmpty) {
      try {
        await _biometrics.invokeMethod<bool>('disable');
      } on PlatformException {
        // A removed PIN disables the app lock even if cleanup needs a retry.
      }
      await _refreshBiometrics();
    }
    if (!mounted) return true;
    setState(() {
      _pinEnabled = next.isNotEmpty;
      if (!_pinEnabled) _locked = false;
    });
    _idle?.cancel();
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      _lock();
    } else {
      _resetIdle();
    }
    return true;
  }

  Future<void> _openDatabase() async {
    final database = await NativeStore.openJournal();
    if (!mounted) {
      await database.close();
      return;
    }
    _database = database;
    if (await database.select(database.profile).getSingleOrNull() != null) {
      _repository = await NativeJournalRepository.load(database);
      _queueReminders();
    }
  }

  Future<void> _startFresh() async {
    setState(() => _busy = true);
    await _prepare(() async {
      final database = _database!;
      await NativeStore.initializeProfile(database);
      _repository = await NativeJournalRepository.load(database);
      _queueReminders();
    });
  }

  Future<void> _prepare(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (error) {
      final database = _database;
      _database = null;
      if (database != null) await database.close();
      _failed = true;
      _failure = JournalOpenException.classify(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _idle?.cancel();
    _reminderRefresh?.cancel();
    journalRemindersChannel.setMethodCallHandler(null);
    _backupBytes = null;
    _backupView.dispose();
    _exporting.dispose();
    _biometricStatus.dispose();
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_onKey);
    final database = _database;
    _database = null;
    if (database != null) unawaited(database.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_locked && !_busy) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: journalTheme(Brightness.light),
        darkTheme: journalTheme(Brightness.dark),
        key: const ValueKey('locked'),
        home: ValueListenableBuilder(
          valueListenable: _biometricStatus,
          builder: (_, status, _) => JournalPinForm(
            enabled: true,
            unlock: true,
            onSubmit: _unlock,
            retryWait: _pin.retryWait,
            onBiometricUnlock: status.enabled ? _unlockBiometrics : null,
            onErase: () async =>
                _locked &&
                await _appReset.invokeMethod<bool>('eraseAppData') == true,
          ),
        ),
      );
    }
    final repository = _repository;
    if (!_locked && repository != null) {
      return Listener(
        onPointerDown: (_) => _resetIdle(),
        onPointerMove: (_) => _resetIdle(),
        onPointerSignal: (_) => _resetIdle(),
        child: JournalApp(
          key: ObjectKey(repository),
          environment: AppEnvironment.production(repository),
          onJournalChanged: _queueReminders,
          messengerKey: _messenger,
          navigatorKey: _journalNavigator,
          exportSettings: (_) => JournalExport(
            onCsv: () => _exportDocument('saveCsv'),
            onPdf: () => _exportDocument('savePdf'),
            onShare: () => _exportDocument('sharePdf'),
            busy: _exporting,
          ),
          backupSettings: _backupPage,
          reminderSettings: (_) =>
              ReminderSettings(onPermissionChanged: _queueReminders),
          privacySettings: (_) => ValueListenableBuilder(
            valueListenable: _biometricStatus,
            builder: (_, status, _) => JournalPinForm(
              enabled: _pinEnabled,
              onSubmit: _configurePin,
              retryWait: _pin.retryWait,
              onEraseWithPin: _eraseFromSettings,
              onConfigureBiometrics:
                  _pinEnabled && (status.available || status.enabled)
                  ? _configureBiometrics
                  : null,
              biometricsEnabled: status.enabled,
            ),
          ),
        ),
      );
    }
    return MaterialApp(
      key: ValueKey(_failed),
      title: 'Health Journal',
      debugShowCheckedModeBanner: false,
      theme: journalTheme(Brightness.light),
      darkTheme: journalTheme(Brightness.dark),
      home: Scaffold(
        appBar: AppBar(title: const Text('Health Journal')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _busy
                  ? const CircularProgressIndicator(
                      semanticsLabel: 'Opening encrypted journal',
                    )
                  : _failed
                  ? JournalUnavailable(
                      failure: _failure,
                      onRetry: () {
                        setState(() {
                          _failed = false;
                          _busy = true;
                        });
                        unawaited(_checkPin());
                      },
                      onErase: () async =>
                          _failed &&
                          await _appReset.invokeMethod<bool>('eraseAppData') ==
                              true,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        Text(
                          'Your private journal',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const Text(
                          'Your records stay on this device in encrypted storage. Health Journal records what you report and does not provide medical advice.',
                        ),
                        const Text(journalUrgentCare),
                        FilledButton(
                          onPressed: _startFresh,
                          child: const Text('Start fresh'),
                        ),
                        Builder(
                          builder: (context) => OutlinedButton(
                            onPressed: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute(builder: _backupPage),
                            ),
                            child: const Text('Restore existing backup'),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
