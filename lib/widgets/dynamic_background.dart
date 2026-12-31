import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/weather_models.dart';

class DynamicPrayerBackground extends StatelessWidget {
  final int? prayerId;
  final WeatherState weatherState;

  const DynamicPrayerBackground({
    super.key,
    required this.prayerId,
    required this.weatherState,
  });

  @override
  Widget build(BuildContext context) {
    final stops = _paletteFor(prayerId ?? 5, weatherState.mood);
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: stops,
            ),
          ),
        ),
        const IgnorePointer(
          child: CustomPaint(
            painter: _IslamicPatternPainter(),
          ),
        ),
      ],
    );
  }

  static List<Color> _paletteFor(int prayerId, WeatherMood mood) {
    switch (prayerId) {
      case 0: // Fajr (pre-dawn indigo/violet)
        return mood == WeatherMood.overcast || mood == WeatherMood.storm
            ? const [Color(0xFF0A0818), Color(0xFF161326), Color(0xFF211E32)]
            : const [Color(0xFF0A0826), Color(0xFF140F47), Color(0xFF261761)];
      case 1: // Shuruq (sunrise rose/amber)
        return mood == WeatherMood.overcast || mood == WeatherMood.storm
            ? const [Color(0xFF1D1A29), Color(0xFF3E2D35), Color(0xFF5A4540)]
            : const [Color(0xFF1C1238), Color(0xFF752642), Color(0xFFD1661F)];
      case 2: // Dhuhr (midday deep sky blue)
        return mood == WeatherMood.overcast || mood == WeatherMood.precipitation
            ? const [Color(0xFF1C2938), Color(0xFF2B3E50), Color(0xFF3E5266)]
            : const [Color(0xFF0F2B5B), Color(0xFF1C4E80), Color(0xFF2E74A6)];
      case 3: // Asr (warm afternoon)
        return mood == WeatherMood.overcast || mood == WeatherMood.precipitation
            ? const [Color(0xFF1F2430), Color(0xFF383C47), Color(0xFF4F4C4B)]
            : const [Color(0xFF172C4F), Color(0xFF3F5778), Color(0xFF8C6842)];
      case 4: // Maghrib (sunset crimson/gold)
        return mood == WeatherMood.overcast || mood == WeatherMood.storm
            ? const [Color(0xFF161324), Color(0xFF33212D), Color(0xFF4A2E2B)]
            : const [Color(0xFF120C2B), Color(0xFF591D3A), Color(0xFFB34722)];
      default: // Isha (night cosmos)
        return const [Color(0xFF070712), Color(0xFF0E1024), Color(0xFF161A33)];
    }
  }
}

class _IslamicPatternPainter extends CustomPainter {
  const _IslamicPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const tile = 64.0;
    final cols = (size.width / tile).ceil() + 1;
    final rows = (size.height / tile).ceil() + 1;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = c * tile;
        final cy = r * tile;
        _drawOctagram(canvas, Offset(cx, cy), tile * 0.28, paint);
      }
    }
  }

  void _drawOctagram(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
