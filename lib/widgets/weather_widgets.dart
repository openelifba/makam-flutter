import 'package:material_ui/material_ui.dart';

import '../models/weather_models.dart';
import '../theme/makam_theme.dart';

class WeatherChip extends StatelessWidget {
  final WeatherState state;
  final VoidCallback onTap;

  const WeatherChip({
    super.key,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (state.status == WeatherStatus.loaded && state.snapshot != null) {
      final snap = state.snapshot!;
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MakamColors.gold.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(snap.icon, size: 15, color: MakamColors.gold),
              const SizedBox(width: 6),
              Text(
                '${snap.temperature}°C · ${snap.shortCondition}',
                style: const TextStyle(
                  fontSize: 12,
                  color: MakamColors.sand,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.status == WeatherStatus.loading) {
      return const SizedBox(
        height: 24,
        width: 24,
        child: Padding(
          padding: EdgeInsets.all(4),
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: MakamColors.gold,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class WeatherDetailSheet extends StatelessWidget {
  final WeatherSnapshot snapshot;

  const WeatherDetailSheet({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      decoration: const BoxDecoration(
        color: MakamColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: MakamColors.sandDim,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Icon(snapshot.icon, size: 42, color: MakamColors.gold),
          const SizedBox(height: 8),
          Text(
            '${snapshot.temperature}°C',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w600,
              color: MakamColors.white,
            ),
          ),
          Text(
            snapshot.shortCondition,
            style: const TextStyle(fontSize: 15, color: MakamColors.sand),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _stat('Feels Like', '${snapshot.feelsLike}°C', Icons.thermostat),
              _stat('Humidity', '${snapshot.humidity}%', Icons.water_drop_outlined),
              _stat('Wind', '${snapshot.windSpeed} km/h', Icons.air),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: MakamColors.gold),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: MakamColors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: MakamColors.sandDim),
        ),
      ],
    );
  }
}
