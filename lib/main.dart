import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'l10n/app_language.dart';
import 'providers/habit_provider.dart';
import 'providers/prayer_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/main_tab_screen.dart';
import 'services/api_client.dart';
import 'services/makam_api.dart';
import 'theme/makam_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  final makamApi = MakamApi(apiClient);
  runApp(MakamApp(api: makamApi));
}

class MakamApp extends StatelessWidget {
  final MakamApi api;
  final bool autoFetch;

  const MakamApp({
    super.key,
    required this.api,
    this.autoFetch = true,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()..load()),
        ChangeNotifierProvider(create: (_) => SettingsProvider(api)),
        ChangeNotifierProvider(create: (_) => PrayerProvider()),
        ChangeNotifierProvider(create: (_) => HabitProvider(api)),
      ],
      child: _MakamRoot(autoFetch: autoFetch),
    );
  }
}

class _MakamRoot extends StatefulWidget {
  final bool autoFetch;

  const _MakamRoot({required this.autoFetch});

  @override
  State<_MakamRoot> createState() => _MakamRootState();
}

class _MakamRootState extends State<_MakamRoot> {
  @override
  void initState() {
    super.initState();
    if (widget.autoFetch) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final settings = context.read<SettingsProvider>();
        final prayerVm = context.read<PrayerProvider>();
        await settings.loadSavedSettings();
        await prayerVm.fetchPrayers(
          districtId: settings.savedDistrictId,
          locationLabel: settings.savedLocationLabel,
          lat: settings.savedLat,
          lon: settings.savedLon,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return MaterialApp(
      title: 'Makam',
      debugShowCheckedModeBanner: false,
      theme: MakamTheme.darkTheme,
      builder: (context, child) {
        return Directionality(
          textDirection:
              lang.current.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainTabScreen(),
    );
  }
}
