import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/prayer_models.dart';

class EzanVaktiService {
  static const String _baseUrl = 'https://ezanvakti.emushaf.net';

  final http.Client _http;

  EzanVaktiService({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  Future<DailyPrayerSchedule> fetchTodayPrayerTimes(String districtId) async {
    final res = await _http
        .get(
          Uri.parse('$_baseUrl/vakitler/$districtId'),
          headers: const {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 20));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to load prayer times (HTTP ${res.statusCode})');
    }

    final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    Map<String, dynamic>? match;
    for (final raw in list) {
      final item = raw as Map<String, dynamic>;
      final iso = item['MiladiTarihUzunIso8601'] as String?;
      if (iso == null) continue;
      final parsed = DateTime.tryParse(iso)?.toLocal();
      if (parsed != null &&
          parsed.year == today.year &&
          parsed.month == today.month &&
          parsed.day == today.day) {
        match = item;
        break;
      }
    }

    if (match == null) {
      throw Exception('No prayer times found for today.');
    }

    final timeStrings = [
      match['Imsak'] as String? ?? '',
      match['Gunes'] as String? ?? '',
      match['Ogle'] as String? ?? '',
      match['Ikindi'] as String? ?? '',
      match['Aksam'] as String? ?? '',
      match['Yatsi'] as String? ?? '',
    ];

    final prayers = <Prayer>[];
    for (var i = 0; i < 6; i++) {
      final parts = timeStrings[i].split(':');
      if (parts.length < 2) {
        throw Exception('Invalid prayer time format: ${timeStrings[i]}');
      }
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final meta = PrayerMetadata.catalogue[i];
      prayers.add(
        Prayer(
          id: i,
          name: meta.name,
          arabicName: meta.arabicName,
          icon: meta.icon,
          time: DateTime(today.year, today.month, today.day, hour, minute),
        ),
      );
    }

    return DailyPrayerSchedule(date: today, prayers: prayers);
  }
}
