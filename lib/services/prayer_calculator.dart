import '../models/prayer_models.dart';

class PrayerCalculator {
  static PrayerContext? context({
    required DailyPrayerSchedule schedule,
    DailyPrayerSchedule? tomorrow,
    DateTime? at,
  }) {
    final ref = at ?? DateTime.now();
    final prayers = schedule.prayers;
    if (prayers.length < 6) return null;

    Prayer? current;
    for (final p in prayers) {
      if (!p.time.isAfter(ref)) {
        current = p;
      }
    }

    if (current == null) {
      // Before Fajr: synthesise yesterday's Isha (Fajr - 8h)
      final imsak = prayers[0];
      final yatsiMeta = PrayerMetadata.catalogue[5];
      final yatsiTime = imsak.time.subtract(const Duration(hours: 8));
      final syntheticYatsi = Prayer(
        id: 5,
        name: yatsiMeta.name,
        arabicName: yatsiMeta.arabicName,
        icon: yatsiMeta.icon,
        time: yatsiTime,
      );
      return PrayerContext(
        current: syntheticYatsi,
        next: imsak,
        windowStart: yatsiTime,
        windowEnd: imsak.time,
      );
    }

    if (current.id < prayers.length - 1) {
      final next = prayers[current.id + 1];
      return PrayerContext(
        current: current,
        next: next,
        windowStart: current.time,
        windowEnd: next.time,
      );
    } else {
      final tomorrowImsak = tomorrow?.imsak ?? _syntheticTomorrowImsak(current);
      return PrayerContext(
        current: current,
        next: tomorrowImsak,
        windowStart: current.time,
        windowEnd: tomorrowImsak.time,
      );
    }
  }

  static String countdownHMS({required DateTime to, DateTime? from}) {
    final ref = from ?? DateTime.now();
    final diff = to.difference(ref).inSeconds;
    final seconds = diff < 0 ? 0 : diff;
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static String countdownString({required DateTime to, DateTime? from}) {
    final ref = from ?? DateTime.now();
    final seconds = to.difference(ref).inSeconds;
    if (seconds <= 0) return '—';
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    if (hours > 0) {
      return '${hours}s ${minutes.toString().padLeft(2, '0')}d';
    } else if (minutes > 0) {
      return '${minutes}d ${secs.toString().padLeft(2, '0')}s';
    }
    return '${secs}s';
  }

  static double elapsedFraction({
    required DateTime windowStart,
    required DateTime windowEnd,
    DateTime? at,
  }) {
    final ref = at ?? DateTime.now();
    final total = windowEnd.difference(windowStart).inMilliseconds;
    if (total <= 0) return 0.0;
    final elapsed = ref.difference(windowStart).inMilliseconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  static Prayer _syntheticTomorrowImsak(Prayer yatsi) {
    final meta = PrayerMetadata.catalogue[0];
    return Prayer(
      id: 0,
      name: meta.name,
      arabicName: meta.arabicName,
      icon: meta.icon,
      time: yatsi.time.add(const Duration(hours: 8)),
    );
  }
}
