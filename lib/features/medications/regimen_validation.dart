String? validateCourseEnd(DateTime? end, DateTime effectiveStart) =>
    end == null || !end.isAfter(effectiveStart)
    ? 'Choose an end date after the effective start.'
    : null;

/// Plain-language text for a rejected regimen. Domain validation messages
/// describe rules for developers; this names what the person can fix.
String regimenInputError(ArgumentError invalid) {
  final message = '${invalid.message}';
  if (message.contains('repeat the same')) {
    return 'Two dose times repeat on the same weekday. Remove or change one.';
  }
  if (message.contains('PRN has no due times')) {
    return 'Add at least one dose time and weekday. A course also needs an '
        'end date.';
  }
  if (message.contains('local time and weekdays')) {
    return 'Choose at least one weekday for each dose time.';
  }
  return 'Enter a positive dose amount and a unit, and make sure any end '
      'date is after the start date.';
}
