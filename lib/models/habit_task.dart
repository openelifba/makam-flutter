enum TimePeriod {
  fajr('fajr'),
  shuruq('shuruq'),
  dhuhr('dhuhr'),
  asr('asr'),
  maghrib('maghrib'),
  isha('isha');

  const TimePeriod(this.value);
  final String value;

  static TimePeriod fromString(String value) {
    return TimePeriod.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TimePeriod.fajr,
    );
  }
}

enum RepeatFrequency {
  none('none'),
  daily('daily'),
  weekly('weekly'),
  monthly('monthly'),
  yearly('yearly'),
  custom('custom');

  const RepeatFrequency(this.value);
  final String value;

  static RepeatFrequency fromString(String value) {
    return RepeatFrequency.values.firstWhere(
      (e) => e.value == value,
      orElse: () => RepeatFrequency.none,
    );
  }
}

class HabitTask {
  final String id;
  final String title;
  final String date; // yyyy-MM-dd
  final TimePeriod timePeriod;
  final int duration;
  final String? notes;
  final bool isCompleted;
  final RepeatFrequency repeatFrequency;
  final String? seriesId;

  const HabitTask({
    required this.id,
    required this.title,
    required this.date,
    required this.timePeriod,
    required this.duration,
    this.notes,
    required this.isCompleted,
    required this.repeatFrequency,
    this.seriesId,
  });

  factory HabitTask.fromJson(Map<String, dynamic> json) {
    return HabitTask(
      id: json['id'] as String,
      title: json['title'] as String,
      date: json['date'] as String,
      timePeriod: TimePeriod.fromString(json['timePeriod'] as String),
      duration: (json['duration'] as num).toInt(),
      notes: json['notes'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      repeatFrequency: RepeatFrequency.fromString(
        json['repeatFrequency'] as String? ?? 'none',
      ),
      seriesId: json['seriesId'] as String?,
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        'title': title,
        'date': date,
        'timePeriod': timePeriod.value,
        'duration': duration,
        'notes': notes,
        'isCompleted': isCompleted,
        'repeatFrequency': repeatFrequency.value,
      };

  HabitTask copyWith({
    String? title,
    String? date,
    TimePeriod? timePeriod,
    int? duration,
    String? notes,
    bool? isCompleted,
    RepeatFrequency? repeatFrequency,
  }) {
    return HabitTask(
      id: id,
      title: title ?? this.title,
      date: date ?? this.date,
      timePeriod: timePeriod ?? this.timePeriod,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      repeatFrequency: repeatFrequency ?? this.repeatFrequency,
      seriesId: seriesId,
    );
  }
}
