import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/habit_task.dart';
import '../services/makam_api.dart';

class HabitProvider extends ChangeNotifier {
  final MakamApi api;

  List<HabitTask> tasks = [];
  bool isLoading = false;
  String? errorMessage;
  String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  HabitProvider(this.api);

  Future<void> fetchTasks(String date) async {
    currentDate = date;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      tasks = await api.fetchTasks(date);
    } catch (e) {
      errorMessage = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> create({
    required String title,
    required String date,
    required TimePeriod timePeriod,
    required int duration,
    String? notes,
    required RepeatFrequency repeatFrequency,
  }) async {
    try {
      await api.createTask(
        title: title,
        date: date,
        timePeriod: timePeriod,
        duration: duration,
        notes: notes,
        repeatFrequency: repeatFrequency,
      );
      await fetchTasks(currentDate);
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> update(HabitTask task) async {
    try {
      final updated = await api.updateTask(task);
      final idx = tasks.indexWhere((t) => t.id == updated.id);
      if (idx != -1 && updated.date == currentDate) {
        tasks[idx] = updated;
        notifyListeners();
      } else {
        await fetchTasks(currentDate);
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleCompletion(HabitTask task) async {
    try {
      final updated = await api.toggleCompletion(task.id);
      final idx = tasks.indexWhere((t) => t.id == updated.id);
      if (idx != -1) {
        tasks[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> delete(HabitTask task) async {
    final backup = List<HabitTask>.from(tasks);
    tasks.removeWhere((t) => t.id == task.id);
    notifyListeners();
    try {
      await api.deleteTask(task.id);
    } catch (_) {
      tasks = backup;
      notifyListeners();
    }
  }

  Future<void> deleteSeries(String seriesId) async {
    final backup = List<HabitTask>.from(tasks);
    tasks.removeWhere((t) => t.seriesId == seriesId);
    notifyListeners();
    try {
      await api.deleteSeries(seriesId);
    } catch (_) {
      tasks = backup;
      notifyListeners();
    }
  }

  Future<void> copy(HabitTask task) => create(
        title: task.title,
        date: task.date,
        timePeriod: task.timePeriod,
        duration: task.duration,
        notes: task.notes,
        repeatFrequency: task.repeatFrequency,
      );

  Future<void> reschedule(HabitTask task, String newDate, TimePeriod period) {
    return update(task.copyWith(date: newDate, timePeriod: period));
  }

  Future<void> rescheduleToTomorrow(HabitTask task) {
    final parsed = DateTime.tryParse(task.date) ?? DateTime.now();
    final tomorrow = DateFormat('yyyy-MM-dd')
        .format(parsed.add(const Duration(days: 1)));
    return reschedule(task, tomorrow, task.timePeriod);
  }
}
