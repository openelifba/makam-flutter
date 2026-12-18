import 'package:flutter_test/flutter_test.dart';
import 'package:makam_flutter/services/qibla_calculator.dart';

void main() {
  test('Istanbul bearing to Kaaba is roughly 151 degrees and ~2400 km', () {
    final bearing =
        QiblaCalculator.bearingDegrees(lat: 41.0082, lon: 28.9784);
    final distance = QiblaCalculator.distanceKm(lat: 41.0082, lon: 28.9784);

    expect(bearing, closeTo(151.6, 2.0));
    expect(distance, closeTo(2400.0, 100.0));
  });

  test('New York bearing to Kaaba is roughly 58.5 degrees', () {
    final bearing =
        QiblaCalculator.bearingDegrees(lat: 40.7128, lon: -74.0060);
    expect(bearing, closeTo(58.5, 2.0));
  });
}
