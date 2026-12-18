import 'package:flutter_test/flutter_test.dart';
import 'package:makam_flutter/models/prayer_models.dart';
import 'package:makam_flutter/services/prayer_calculator.dart';

DailyPrayerSchedule _sampleSchedule() {
  final day = DateTime(2026, 3, 14);
  final times = [
    DateTime(2026, 3, 14, 5, 30),
    DateTime(2026, 3, 14, 7, 0),
    DateTime(2026, 3, 14, 13, 15),
    DateTime(2026, 3, 14, 16, 30),
    DateTime(2026, 3, 14, 19, 10),
    DateTime(2026, 3, 14, 20, 30),
  ];
  return DailyPrayerSchedule(
    date: day,
    prayers: List.generate(6, (i) {
      final meta = PrayerMetadata.catalogue[i];
      return Prayer(
        id: i,
        name: meta.name,
        arabicName: meta.arabicName,
        icon: meta.icon,
        time: times[i],
      );
    }),
  );
}

void main() {
  test('active prayer window during Dhuhr', () {
    final schedule = _sampleSchedule();
    final ref = DateTime(2026, 3, 14, 14, 0);
    final ctx = PrayerCalculator.context(schedule: schedule, at: ref)!;

    expect(ctx.current.id, 2); // Dhuhr
    expect(ctx.next.id, 3); // Asr
    expect(ctx.countdownHMS(ref), '2:30:00');
  });

  test('before Fajr wraps to synthetic yesterday Isha', () {
    final schedule = _sampleSchedule();
    final ref = DateTime(2026, 3, 14, 3, 0);
    final ctx = PrayerCalculator.context(schedule: schedule, at: ref)!;

    expect(ctx.current.id, 5); // Synthetic Isha
    expect(ctx.next.id, 0); // Fajr
    expect(ctx.countdownHMS(ref), '2:30:00');
  });

  test('after Isha wraps to synthetic tomorrow Fajr', () {
    final schedule = _sampleSchedule();
    final ref = DateTime(2026, 3, 14, 22, 0);
    final ctx = PrayerCalculator.context(schedule: schedule, at: ref)!;

    expect(ctx.current.id, 5); // Isha
    expect(ctx.next.id, 0); // Tomorrow Fajr
  });

  test('elapsedFraction clamps between 0 and 1', () {
    final start = DateTime(2026, 3, 14, 12, 0);
    final end = DateTime(2026, 3, 14, 14, 0);

    expect(
      PrayerCalculator.elapsedFraction(
          windowStart: start, windowEnd: end, at: DateTime(2026, 3, 14, 13, 0)),
      closeTo(0.5, 0.001),
    );
    expect(
      PrayerCalculator.elapsedFraction(
          windowStart: start, windowEnd: end, at: DateTime(2026, 3, 14, 11, 0)),
      0.0,
    );
    expect(
      PrayerCalculator.elapsedFraction(
          windowStart: start, windowEnd: end, at: DateTime(2026, 3, 14, 15, 0)),
      1.0,
    );
  });
}
