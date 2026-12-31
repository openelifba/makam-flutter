import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makam_flutter/l10n/app_language.dart';
import 'package:makam_flutter/models/habit_task.dart';
import 'package:makam_flutter/models/location_models.dart';
import 'package:makam_flutter/providers/habit_provider.dart';
import 'package:makam_flutter/providers/prayer_provider.dart';
import 'package:makam_flutter/providers/settings_provider.dart';
import 'package:makam_flutter/screens/main_tab_screen.dart';
import 'package:makam_flutter/services/api_client.dart';
import 'package:makam_flutter/services/makam_api.dart';
import 'package:makam_flutter/theme/makam_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeMakamApi extends MakamApi {
  _FakeMakamApi() : super(ApiClient(baseUrl: 'http://127.0.0.1:1/api'));

  @override
  Future<List<HabitTask>> fetchTasks(String date) async => [];

  @override
  Future<List<Country>> fetchCountries({double? lat, double? lon}) async => [];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MainTabScreen renders 4 tabs without Quran or Shorts',
      (tester) async {
    final api = _FakeMakamApi();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider(api)),
          ChangeNotifierProvider(create: (_) => PrayerProvider()),
          ChangeNotifierProvider(create: (_) => HabitProvider(api)),
        ],
        child: MaterialApp(
          theme: MakamTheme.darkTheme,
          home: const MainTabScreen(),
        ),
      ),
    );

    await tester.pump();

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Prayer Times'), findsOneWidget);
    expect(find.text('Qibla'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Quran'), findsNothing);
    expect(find.text('Shorts'), findsNothing);

    await tester.tap(find.text('Habits'));
    await tester.pump();
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.text('Qibla'));
    await tester.pump();
    expect(find.text('Direction of Kaaba'), findsOneWidget);
  });
}
