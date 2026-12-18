import 'package:flutter_test/flutter_test.dart';
import 'package:makam_flutter/l10n/app_language.dart';
import 'package:makam_flutter/models/habit_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('all 7 languages provide non-empty core translations', () async {
    final provider = LanguageProvider();
    for (final lang in AppLanguage.values) {
      await provider.setLanguage(lang);
      expect(provider.str(LK.tabPrayerTimes), isNotEmpty);
      expect(provider.str(LK.tabHabits), isNotEmpty);
      expect(provider.prayerName(0), isNotEmpty);
      expect(provider.repeatLabel(RepeatFrequency.daily), isNotEmpty);
      expect(provider.durationLabel(30), isNotEmpty);
      expect(provider.durationLabel(90), isNotEmpty);
    }
  });

  test('Arabic is marked RTL while others are LTR', () {
    expect(AppLanguage.arabic.isRtl, isTrue);
    expect(AppLanguage.turkish.isRtl, isFalse);
    expect(AppLanguage.english.isRtl, isFalse);
  });
}
