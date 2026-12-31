import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../models/weather_models.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  final http.Client _http;

  WeatherService({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  Future<WeatherSnapshot> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'current':
            'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code',
        'timezone': 'auto',
      },
    );

    final res = await _http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Weather HTTP ${res.statusCode}');
    }

    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>;
    final code = (current['weather_code'] as num?)?.toInt() ?? 0;
    final mapped = _interpretWmo(code);

    return WeatherSnapshot(
      icon: mapped.$1,
      mood: mapped.$2,
      shortCondition: mapped.$3,
      temperature: ((current['temperature_2m'] as num?) ?? 0).round(),
      feelsLike: ((current['apparent_temperature'] as num?) ?? 0).round(),
      humidity: ((current['relative_humidity_2m'] as num?) ?? 0).round(),
      windSpeed: ((current['wind_speed_10m'] as num?) ?? 0).round(),
    );
  }

  static (IconData, WeatherMood, String) _interpretWmo(int code) {
    if (code <= 1) {
      return (Icons.wb_sunny, WeatherMood.clear, 'Açık');
    } else if (code == 2) {
      return (Icons.wb_cloudy, WeatherMood.partlyCloudy, 'Parçalı');
    } else if (code == 3 || code == 45 || code == 48) {
      return (Icons.cloud, WeatherMood.overcast, 'Bulutlu');
    } else if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return (Icons.water_drop, WeatherMood.precipitation, 'Yağmurlu');
    } else if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return (Icons.ac_unit, WeatherMood.snow, 'Karlı');
    } else if (code >= 95) {
      return (Icons.thunderstorm, WeatherMood.storm, 'Fırtına');
    }
    return (Icons.wb_sunny, WeatherMood.clear, 'Açık');
  }
}
