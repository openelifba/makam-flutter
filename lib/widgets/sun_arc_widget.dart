import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/prayer_models.dart';
import '../theme/makam_theme.dart';

class SunArcWidget extends StatelessWidget {
  final List<Prayer> prayers;
  final int currentPrayerId;

  const SunArcWidget({
    super.key,
    required this.prayers,
    required this.currentPrayerId,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: CustomPaint(
          painter: _SunArcPainter(
            prayers: prayers,
            currentPrayerId: currentPrayerId,
            now: DateTime.now(),
          ),
        ),
      ),
    );
  }
}

class _SunArcPainter extends CustomPainter {
  final List<Prayer> prayers;
  final int currentPrayerId;
  final DateTime now;

  _SunArcPainter({
    required this.prayers,
    required this.currentPrayerId,
    required this.now,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.65;
    final amplitude = size.height * 0.45;

    // Horizon dashed/subtle line
    final horizonPaint = Paint()
      ..color = MakamColors.sand.withValues(alpha: 0.25)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      horizonPaint,
    );

    if (prayers.length < 6) return;

    final rise = prayers[1].time;
    final set = prayers[4].time;
    final dayStart = DateTime(now.year, now.month, now.day);
    const totalSecs = 86400.0;

    double yFor(DateTime dt) {
      final r = rise.millisecondsSinceEpoch.toDouble();
      final s = set.millisecondsSinceEpoch.toDouble();
      final t = dt.millisecondsSinceEpoch.toDouble();
      if (s <= r) return horizonY;
      final alt = math.sin(math.pi * (t - r) / (s - r));
      return horizonY - alt * amplitude;
    }

    double xFor(DateTime dt) {
      final secs = dt.difference(dayStart).inSeconds.toDouble();
      return (secs / totalSecs).clamp(0.0, 1.0) * size.width;
    }

    // Draw full 24h sine wave (daytime gold, nighttime dim)
    final dayPath = Path();
    final nightPath = Path();
    bool inDay = false;
    bool inNight = false;

    const steps = 120;
    for (var i = 0; i <= steps; i++) {
      final dt = dayStart.add(Duration(seconds: (totalSecs * i / steps).round()));
      final x = xFor(dt);
      final y = yFor(dt);
      final isDay = y <= horizonY;
      if (isDay) {
        if (!inDay) {
          dayPath.moveTo(x, y);
          inDay = true;
        } else {
          dayPath.lineTo(x, y);
        }
        inNight = false;
      } else {
        if (!inNight) {
          nightPath.moveTo(x, y);
          inNight = true;
        } else {
          nightPath.lineTo(x, y);
        }
        inDay = false;
      }
    }

    canvas.drawPath(
      nightPath,
      Paint()
        ..color = MakamColors.sand.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawPath(
      dayPath,
      Paint()
        ..color = MakamColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Prayer markers
    for (final p in prayers) {
      final pt = Offset(xFor(p.time), yFor(p.time));
      final isActive = p.id == currentPrayerId;
      canvas.drawCircle(
        pt,
        isActive ? 4.5 : 3.0,
        Paint()..color = isActive ? MakamColors.gold : MakamColors.sandDim,
      );
    }

    // Current sun glow indicator
    final sunPt = Offset(xFor(now), yFor(now));
    canvas.drawCircle(
      sunPt,
      11,
      Paint()..color = MakamColors.gold.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      sunPt,
      5.5,
      Paint()..color = MakamColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) {
    return oldDelegate.currentPrayerId != currentPrayerId ||
        oldDelegate.now.minute != now.minute;
  }
}
