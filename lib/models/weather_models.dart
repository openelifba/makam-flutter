import 'package:material_ui/material_ui.dart';

enum WeatherMood {
  clear,
  partlyCloudy,
  overcast,
  precipitation,
  snow,
  storm,
}

enum WeatherStatus { idle, loading, loaded, failed }

class WeatherSnapshot {
  final IconData icon;
  final WeatherMood mood;
  final int temperature;
  final int feelsLike;
  final int humidity;
  final int windSpeed;
  final String shortCondition;

  const WeatherSnapshot({
    required this.icon,
    required this.mood,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.shortCondition,
  });
}

class WeatherState {
  final WeatherStatus status;
  final WeatherSnapshot? snapshot;

  const WeatherState._(this.status, this.snapshot);

  const WeatherState.idle() : this._(WeatherStatus.idle, null);
  const WeatherState.loading() : this._(WeatherStatus.loading, null);
  const WeatherState.loaded(WeatherSnapshot snapshot)
      : this._(WeatherStatus.loaded, snapshot);
  const WeatherState.failed() : this._(WeatherStatus.failed, null);

  WeatherMood get mood => snapshot?.mood ?? WeatherMood.clear;
}
