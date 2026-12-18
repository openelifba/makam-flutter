import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/prayer_models.dart';
import '../models/weather_models.dart';
import '../services/ezan_vakti_service.dart';
import '../services/prayer_calculator.dart';
import '../services/weather_service.dart';

class PrayerProvider extends ChangeNotifier {
  final EzanVaktiService ezanService;
  final WeatherService weatherService;

  DailyPrayerSchedule? schedule;
  PrayerContext? context;
  bool isLoading = false;
  String? errorMessage;
  String locationName = 'İstanbul';
  WeatherState weatherState = const WeatherState.idle();

  Timer? _timer;

  PrayerProvider({
    EzanVaktiService? ezanService,
    WeatherService? weatherService,
  })  : ezanService = ezanService ?? EzanVaktiService(),
        weatherService = weatherService ?? WeatherService() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      refreshContext();
    });
  }

  Future<void> fetchPrayers({
    required String districtId,
    required String locationLabel,
    required double lat,
    required double lon,
  }) async {
    isLoading = true;
    errorMessage = null;
    locationName = locationLabel;
    notifyListeners();

    try {
      schedule = await ezanService.fetchTodayPrayerTimes(districtId);
      context = PrayerCalculator.context(schedule: schedule!);
      isLoading = false;
      notifyListeners();

      await fetchWeather(lat: lat, lon: lon);
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWeather({required double lat, required double lon}) async {
    if (weatherState.status != WeatherStatus.loaded) {
      weatherState = const WeatherState.loading();
      notifyListeners();
    }
    try {
      final snapshot = await weatherService.fetchWeather(
        latitude: lat,
        longitude: lon,
      );
      weatherState = WeatherState.loaded(snapshot);
    } catch (_) {
      if (weatherState.status == WeatherStatus.loading) {
        weatherState = const WeatherState.failed();
      }
    }
    notifyListeners();
  }

  void refreshContext() {
    if (schedule == null) return;
    context = PrayerCalculator.context(schedule: schedule!);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
