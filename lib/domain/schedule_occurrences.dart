import 'medication.dart';
import 'regimen.dart';

final class ScheduleOccurrence {
  const ScheduleOccurrence(this.key, this.at);
  final String key;
  final DateTime at;
}

/// Device-local wall time. A clock minute skipped by a daylight-saving gap
/// moves forward by the length of the gap (02:30 becomes 03:30), so a dose is
/// never silently dropped. Repeated clock minutes use the earlier instant. The key identifies the
/// regimen and wall-clock slot, including when a traveller changes timezone.
List<ScheduleOccurrence> occurrencesForDate(
  Regimen regimen,
  DateTime date, {
  DateTime Function(DateTime)? localize,
  Duration Function(DateTime)? offsetAt,
}) {
  final civilDate = DateTime.utc(date.year, date.month, date.day);
  final toWall = localize ?? (instant) => instant.toLocal();
  final offset = offsetAt ?? (instant) => instant.toLocal().timeZoneOffset;
  final offsets = {
    for (var hours = -36; hours <= 36; hours += 6)
      offset(civilDate.add(Duration(hours: hours))),
  };
  final occurrences = <ScheduleOccurrence>[];
  for (final rule in regimen.rules) {
    if (!rule.weekdays.contains(civilDate.weekday)) continue;
    final wall = civilDate.add(
      Duration(hours: rule.hour, minutes: rule.minute),
    );
    final candidates = offsets.map(wall.subtract).where((instant) {
      final local = toWall(instant);
      return local.year == wall.year &&
          local.month == wall.month &&
          local.day == wall.day &&
          local.hour == wall.hour &&
          local.minute == wall.minute;
    }).toList()..sort();
    final at = candidates.isNotEmpty
        ? candidates.first
        : _afterGap(wall, offsets, toWall);
    if (at == null || !regimen.contains(at)) continue;
    occurrences.add(
      ScheduleOccurrence(
        '${regimen.id}:${civilDate.toIso8601String().split('T').first}:${rule.localTime}',
        at,
      ),
    );
  }
  return occurrences..sort((a, b) => a.at.compareTo(b.at));
}

/// A wall time inside a gap has no instant. Interpreting it with the offset in
/// force before the gap lands just after the gap, shifted by the gap length.
DateTime? _afterGap(
  DateTime wall,
  Iterable<Duration> offsets,
  DateTime Function(DateTime) toWall,
) {
  DateTime asWall(DateTime local) => DateTime.utc(
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute,
  );
  final later = offsets.map(wall.subtract).where((instant) {
    final shift = asWall(toWall(instant)).difference(wall);
    return shift > Duration.zero && shift <= const Duration(hours: 3);
  }).toList()..sort();
  return later.isEmpty ? null : later.first;
}

/// Only the end of each explicit correction chain describes the current
/// outcome. Repository reads do not have to return rows in insertion order.
Map<String, AdministrationStatus> occurrenceOutcomes(
  Iterable<Administration> events,
) {
  final superseded = events.map((event) => event.correctsId).toSet();
  return {
    for (final event in events)
      if (!superseded.contains(event.id)) ?event.occurrenceKey: event.status,
  };
}
