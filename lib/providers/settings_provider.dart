import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/location_models.dart';
import '../services/makam_api.dart';

class SettingsProvider extends ChangeNotifier {
  static const String districtIdKey = 'makam.selectedDistrictId';
  static const String districtNameKey = 'makam.selectedDistrictName';
  static const String cityNameKey = 'makam.selectedStateName';
  static const String countryNameKey = 'makam.selectedCountryName';
  static const String latKey = 'makam.selectedLat';
  static const String lonKey = 'makam.selectedLon';
  static const String azanReminderKey = 'makam.azanReminderEnabled';

  final MakamApi api;

  String savedDistrictId = '9541';
  String savedDistrictName = 'İstanbul';
  String savedCityName = 'İstanbul';
  String savedCountryName = 'Türkiye';
  double savedLat = 41.0082;
  double savedLon = 28.9784;
  bool azanReminderEnabled = true;

  List<Country> countries = [];
  List<City> cities = [];
  List<District> districts = [];

  Country? selectedCountry;
  City? selectedCity;
  District? selectedDistrict;

  bool isLoadingCountries = false;
  bool isLoadingCities = false;
  bool isLoadingDistricts = false;
  String? errorMessage;

  SettingsProvider(this.api);

  String get savedLocationLabel {
    if (savedDistrictName.isNotEmpty) return savedDistrictName;
    if (savedCityName.isNotEmpty) return savedCityName;
    return 'İstanbul';
  }

  Future<void> loadSavedSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(districtIdKey) == null) {
      await prefs.setString(districtIdKey, '9541');
      await prefs.setString(districtNameKey, 'İstanbul');
      await prefs.setString(cityNameKey, 'İstanbul');
      await prefs.setString(countryNameKey, 'Türkiye');
      await prefs.setDouble(latKey, 41.0082);
      await prefs.setDouble(lonKey, 28.9784);
    }

    savedDistrictId = prefs.getString(districtIdKey) ?? '9541';
    savedDistrictName = prefs.getString(districtNameKey) ?? 'İstanbul';
    savedCityName = prefs.getString(cityNameKey) ?? 'İstanbul';
    savedCountryName = prefs.getString(countryNameKey) ?? 'Türkiye';
    savedLat = prefs.getDouble(latKey) ?? 41.0082;
    savedLon = prefs.getDouble(lonKey) ?? 28.9784;
    azanReminderEnabled = prefs.getBool(azanReminderKey) ?? true;
    notifyListeners();
  }

  Future<void> setAzanReminder(bool enabled) async {
    azanReminderEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(azanReminderKey, enabled);
  }

  Future<void> loadCountries({double? lat, double? lon}) async {
    isLoadingCountries = true;
    errorMessage = null;
    notifyListeners();
    try {
      countries = await api.fetchCountries(lat: lat, lon: lon);
    } catch (e) {
      errorMessage = e.toString();
    }
    isLoadingCountries = false;
    notifyListeners();
  }

  Future<void> selectCountry(Country country, {double? lat, double? lon}) async {
    selectedCountry = country;
    selectedCity = null;
    selectedDistrict = null;
    cities = [];
    districts = [];
    isLoadingCities = true;
    errorMessage = null;
    notifyListeners();
    try {
      cities = await api.fetchCities(country.id, lat: lat, lon: lon);
    } catch (e) {
      errorMessage = e.toString();
    }
    isLoadingCities = false;
    notifyListeners();
  }

  Future<void> selectCity(City city, {double? lat, double? lon}) async {
    selectedCity = city;
    selectedDistrict = null;
    districts = [];
    isLoadingDistricts = true;
    errorMessage = null;
    notifyListeners();
    try {
      districts = await api.fetchDistricts(city.id, lat: lat, lon: lon);
    } catch (e) {
      errorMessage = e.toString();
    }
    isLoadingDistricts = false;
    notifyListeners();
  }

  void selectDistrict(District district) {
    selectedDistrict = district;
    notifyListeners();
  }

  Future<void> saveSelectedLocation() async {
    final district = selectedDistrict;
    if (district == null) return;

    savedDistrictId = district.id;
    savedDistrictName = district.name;
    savedCityName = selectedCity?.name ?? savedCityName;
    savedCountryName = selectedCountry?.name ?? savedCountryName;
    if (district.latitude != null && district.longitude != null) {
      savedLat = district.latitude!;
      savedLon = district.longitude!;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(districtIdKey, savedDistrictId);
    await prefs.setString(districtNameKey, savedDistrictName);
    await prefs.setString(cityNameKey, savedCityName);
    await prefs.setString(countryNameKey, savedCountryName);
    await prefs.setDouble(latKey, savedLat);
    await prefs.setDouble(lonKey, savedLon);
  }
}
