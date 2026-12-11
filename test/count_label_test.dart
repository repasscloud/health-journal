import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/domain/display_labels.dart';

void main() {
  test('counts use the singular only for exactly one', () {
    expect(countLabel(0, 'measurement', 'measurements'), '0 measurements');
    expect(countLabel(1, 'measurement', 'measurements'), '1 measurement');
    expect(countLabel(2, 'measurement', 'measurements'), '2 measurements');
    expect(countLabel(1, 'dose record', 'dose records'), '1 dose record');
  });
}
