import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/journal_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (max(la, lb) + .05) / (min(la, lb) + .05);
}

void main() {
  test('severity numbers meet WCAG AA contrast on every fill', () {
    for (final brightness in Brightness.values) {
      for (var severity = 0; severity <= 10; severity++) {
        final ratio = _contrast(
          journalSeverityColor(severity, brightness),
          journalOnSeverityColor(brightness),
        );
        // Marker numbers are small bold text: require the 4.5:1 normal-text
        // threshold rather than the 3:1 large-text one.
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$brightness $severity',
        );
      }
    }
  });
}
