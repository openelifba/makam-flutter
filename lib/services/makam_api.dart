import '../models/habit_task.dart';
import '../models/location_models.dart';
import 'api_client.dart';

class MakamApi {
  final ApiClient client;

  MakamApi(this.client);

  // MARK: - Habits

  Future<List<HabitTask>> fetchTasks(String date) async {
    final data = await client.get('/habits?date=$date') as List<dynamic>;
    return data
        .map((e) => HabitTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<HabitTask>> createTask({
    required String title,
    required String date,
    required TimePeriod timePeriod,
    required int duration,
    String? notes,
    required RepeatFrequency repeatFrequency,
  }) async {
    final data = await client.post(
      '/habits',
      body: {
        'title': title,
        'date': date,
        'timePeriod': timePeriod.value,
        'duration': duration,
        'notes': notes,
        'repeatFrequency': repeatFrequency.value,
      },
    ) as List<dynamic>;
    return data
        .map((e) => HabitTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<HabitTask> updateTask(HabitTask task) async {
    final data = await client.put(
      '/habits/${task.id}',
      body: task.toUpdateJson(),
    ) as Map<String, dynamic>;
    return HabitTask.fromJson(data);
  }

  Future<HabitTask> toggleCompletion(String id) async {
    final data = await client.patch('/habits/$id/completion')
        as Map<String, dynamic>;
    return HabitTask.fromJson(data);
  }

  Future<void> deleteTask(String id) => client.delete('/habits/$id');

  Future<void> deleteSeries(String seriesId) =>
      client.delete('/habits/series/$seriesId');

  // MARK: - Locations

  Future<List<Country>> fetchCountries({double? lat, double? lon}) async {
    final data = await client
        .get('/locations/countries${_locationQuery(lat, lon)}') as List<dynamic>;
    return data
        .map((e) => Country.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<City>> fetchCities(
    String countryId, {
    double? lat,
    double? lon,
  }) async {
    final data = await client.get(
      '/locations/countries/$countryId/cities${_locationQuery(lat, lon)}',
    ) as List<dynamic>;
    return data.map((e) => City.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<District>> fetchDistricts(
    String cityId, {
    double? lat,
    double? lon,
  }) async {
    final data = await client.get(
      '/locations/cities/$cityId/districts${_locationQuery(lat, lon)}',
    ) as List<dynamic>;
    return data
        .map((e) => District.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  String _locationQuery(double? lat, double? lon) {
    if (lat == null || lon == null) return '';
    final rLat = (lat * 100).round() / 100;
    final rLon = (lon * 100).round() / 100;
    return '?lat=$rLat&lon=$rLon';
  }
}
