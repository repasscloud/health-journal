import 'medication.dart';
import 'regimen.dart';

/// "1 measurement", "2 measurements", "0 measurements".
String countLabel(int count, String singular, String plural) =>
    '$count ${count == 1 ? singular : plural}';

/// Plain-language names for domain values, shared by the UI, timeline and
/// reports. Storage and CSV keep the stable enum names.
extension AdministrationStatusLabel on AdministrationStatus {
  String get label => switch (this) {
    AdministrationStatus.taken => 'Taken',
    AdministrationStatus.skipped => 'Skipped',
    AdministrationStatus.missed => 'Missed',
    AdministrationStatus.unknown => 'Unconfirmed',
  };
}

extension MedicationScheduleStateLabel on MedicationScheduleState {
  /// Short status for lists; null when doses are scheduled normally.
  String? get label => switch (this) {
    MedicationScheduleState.active => null,
    MedicationScheduleState.archived => 'Archived',
    MedicationScheduleState.notStarted => 'Not started',
    MedicationScheduleState.paused => 'Paused',
    MedicationScheduleState.stopped => 'Stopped',
  };
}

extension ScheduleKindLabel on ScheduleKind {
  String get label => switch (this) {
    ScheduleKind.fixed => 'Scheduled',
    ScheduleKind.course => 'Course',
    ScheduleKind.prn => 'As needed',
  };
}

String journalQuantity(double value) =>
    value.toString().replaceFirst(RegExp(r'\.0$'), '');

String journalLabel(String value) => value
    .split(RegExp(r'[_ ]+'))
    .where((part) => part.isNotEmpty)
    .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
    .join(' ');
