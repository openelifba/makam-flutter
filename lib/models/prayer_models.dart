import 'package:material_ui/material_ui.dart';

import '../services/prayer_calculator.dart';

class Prayer {
  final int id; // 0 = Fajr .. 5 = Isha
  final String name;
  final String arabicName;
  final IconData icon;
  final DateTime time;

  const Prayer({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.icon,
    required this.time,
  });
}

class DailyPrayerSchedule {
  final DateTime date;
  final List<Prayer> prayers; // Always 6 prayers in order 0..5

  const DailyPrayerSchedule({
    required this.date,
    required this.prayers,
  });

  Prayer get imsak => prayers[0];
  Prayer get gunes => prayers[1];
  Prayer get ogle => prayers[2];
  Prayer get ikindi => prayers[3];
  Prayer get aksam => prayers[4];
  Prayer get yatsi => prayers[5];
}

class PrayerContext {
  final Prayer current;
  final Prayer next;
  final DateTime windowStart;
  final DateTime windowEnd;

  const PrayerContext({
    required this.current,
    required this.next,
    required this.windowStart,
    required this.windowEnd,
  });

  double elapsedFraction([DateTime? at]) {
    return PrayerCalculator.elapsedFraction(
      windowStart: windowStart,
      windowEnd: windowEnd,
      at: at,
    );
  }

  String countdownHMS([DateTime? at]) {
    return PrayerCalculator.countdownHMS(to: windowEnd, from: at);
  }

  String countdownString([DateTime? at]) {
    return PrayerCalculator.countdownString(to: windowEnd, from: at);
  }
}

class PrayerMetaInfo {
  final String name;
  final String arabicName;
  final IconData icon;

  const PrayerMetaInfo({
    required this.name,
    required this.arabicName,
    required this.icon,
  });
}

class PrayerMetadata {
  static const List<PrayerMetaInfo> catalogue = [
    PrayerMetaInfo(
      name: 'İmsak',
      arabicName: 'الفجر',
      icon: Icons.nights_stay_outlined,
    ),
    PrayerMetaInfo(
      name: 'Güneş',
      arabicName: 'الشروق',
      icon: Icons.wb_twilight,
    ),
    PrayerMetaInfo(
      name: 'Öğle',
      arabicName: 'الظهر',
      icon: Icons.wb_sunny_outlined,
    ),
    PrayerMetaInfo(
      name: 'İkindi',
      arabicName: 'العصر',
      icon: Icons.wb_cloudy_outlined,
    ),
    PrayerMetaInfo(
      name: 'Akşam',
      arabicName: 'المغرب',
      icon: Icons.wb_twilight_outlined,
    ),
    PrayerMetaInfo(
      name: 'Yatsı',
      arabicName: 'العشاء',
      icon: Icons.bedtime_outlined,
    ),
  ];
}
