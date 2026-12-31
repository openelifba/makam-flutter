import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/prayer_models.dart';
import '../providers/prayer_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/makam_theme.dart';
import '../widgets/dynamic_background.dart';
import '../widgets/sun_arc_widget.dart';
import '../widgets/weather_widgets.dart';

class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prayerVm = context.watch<PrayerProvider>();
    final settings = context.watch<SettingsProvider>();
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          DynamicPrayerBackground(
            prayerId: prayerVm.context?.current.id,
            weatherState: prayerVm.weatherState,
          ),
          SafeArea(
            child: _buildBody(context, prayerVm, settings, lang),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PrayerProvider prayerVm,
    SettingsProvider settings,
    LanguageProvider lang,
  ) {
    if (prayerVm.isLoading && prayerVm.schedule == null) {
      return const Center(
        child: CircularProgressIndicator(color: MakamColors.gold),
      );
    }

    if (prayerVm.schedule == null && prayerVm.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                prayerVm.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: MakamColors.sand),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: MakamColors.gold,
                  side: const BorderSide(color: MakamColors.gold),
                ),
                onPressed: () => prayerVm.fetchPrayers(
                  districtId: settings.savedDistrictId,
                  locationLabel: settings.savedLocationLabel,
                  lat: settings.savedLat,
                  lon: settings.savedLon,
                ),
                child: Text(lang.str(LK.contentRetry)),
              ),
            ],
          ),
        ),
      );
    }

    final schedule = prayerVm.schedule;
    final ctx = prayerVm.context;
    if (schedule == null) return const SizedBox.shrink();

    return RefreshIndicator(
      color: MakamColors.gold,
      onRefresh: () => prayerVm.fetchPrayers(
        districtId: settings.savedDistrictId,
        locationLabel: settings.savedLocationLabel,
        lat: settings.savedLat,
        lon: settings.savedLon,
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 24),
        children: [
          _buildHeader(context, prayerVm, lang),
          if (ctx != null) _buildActiveCard(schedule, ctx, lang),
          const SizedBox(height: 8),
          ...schedule.prayers.map(
            (prayer) => _buildPrayerRow(
              prayer: prayer,
              isActive: ctx?.current.id == prayer.id,
              lang: lang,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    PrayerProvider prayerVm,
    LanguageProvider lang,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: MakamColors.gold.withValues(alpha: 0.40),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lang.str(LK.contentToday),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MakamColors.sandDim,
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                width: 1,
                height: 10,
                color: MakamColors.sandDim,
              ),
              const Icon(Icons.location_on, size: 12, color: MakamColors.gold),
              const SizedBox(width: 4),
              Text(
                prayerVm.locationName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MakamColors.gold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        WeatherChip(
          state: prayerVm.weatherState,
          onTap: () {
            final snap = prayerVm.weatherState.snapshot;
            if (snap == null) return;
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              builder: (_) => WeatherDetailSheet(snapshot: snap),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActiveCard(
    DailyPrayerSchedule schedule,
    PrayerContext ctx,
    LanguageProvider lang,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          SunArcWidget(
            prayers: schedule.prayers,
            currentPrayerId: ctx.current.id,
          ),
          const SizedBox(height: 12),
          Text(
            lang.prayerName(ctx.current.id).toUpperCase(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.5,
              color: MakamColors.sand,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('HH:mm').format(ctx.current.time),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w300,
              color: MakamColors.sandDim,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ctx.countdownHMS(),
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()],
              color: MakamColors.white,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_forward,
                  size: 12, color: MakamColors.sandDim),
              const SizedBox(width: 4),
              Text(
                lang.untilText(lang.prayerName(ctx.next.id)),
                style: const TextStyle(
                  fontSize: 14,
                  color: MakamColors.sandDim,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerRow({
    required Prayer prayer,
    required bool isActive,
    required LanguageProvider lang,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
      decoration: BoxDecoration(
        color: isActive ? MakamColors.goldDim : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(prayer.icon, size: 18, color: MakamColors.gold),
          const SizedBox(width: 14),
          Text(
            lang.prayerName(prayer.id),
            style: const TextStyle(
              fontSize: 16,
              color: MakamColors.sand,
            ),
          ),
          const Spacer(),
          Text(
            DateFormat('HH:mm').format(prayer.time),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w300,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: MakamColors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
