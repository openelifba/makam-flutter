import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../providers/settings_provider.dart';
import '../services/qibla_calculator.dart';
import '../theme/makam_theme.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double _heading = 0.0;
  StreamSubscription<CompassEvent>? _compassSub;

  @override
  void initState() {
    super.initState();
    try {
      _compassSub = FlutterCompass.events?.listen((event) {
        if (event.heading != null && mounted) {
          setState(() => _heading = event.heading!);
        }
      });
    } catch (_) {
      // Simulator / desktop without magnetometer — falls back to static north.
    }
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final lang = context.watch<LanguageProvider>();

    final bearing = QiblaCalculator.bearingDegrees(
      lat: settings.savedLat,
      lon: settings.savedLon,
    );
    final distanceKm = QiblaCalculator.distanceKm(
      lat: settings.savedLat,
      lon: settings.savedLon,
    );
    final distanceStr = '${distanceKm.round()} km';

    return Scaffold(
      appBar: AppBar(title: Text(lang.str(LK.tabQibla))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                lang.str(LK.qiblaKabeDirection),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: MakamColors.sand,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${bearing.toStringAsFixed(1)}° · ${lang.str(LK.qiblaBearingClockwise)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: MakamColors.sandDim,
                ),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: 260,
                height: 260,
                child: CustomPaint(
                  painter: _QiblaCompassPainter(
                    headingDeg: _heading,
                    qiblaBearingDeg: bearing,
                    north: lang.str(LK.qiblaNorth),
                    east: lang.str(LK.qiblaEast),
                    south: lang.str(LK.qiblaSouth),
                    west: lang.str(LK.qiblaWest),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                lang
                    .str(LK.qiblaDistanceFormat)
                    .replaceAll('%@', distanceStr),
                style: const TextStyle(
                  fontSize: 15,
                  color: MakamColors.gold,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QiblaCompassPainter extends CustomPainter {
  final double headingDeg;
  final double qiblaBearingDeg;
  final String north;
  final String east;
  final String south;
  final String west;

  _QiblaCompassPainter({
    required this.headingDeg,
    required this.qiblaBearingDeg,
    required this.north,
    required this.east,
    required this.south,
    required this.west,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Outer ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = MakamColors.gold.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingDeg * math.pi / 180.0);

    // Cardinal labels
    _drawLabel(canvas, north, Offset(0, -radius + 22), MakamColors.gold);
    _drawLabel(canvas, east, Offset(radius - 22, 0), MakamColors.sandDim);
    _drawLabel(canvas, south, Offset(0, radius - 22), MakamColors.sandDim);
    _drawLabel(canvas, west, Offset(-radius + 22, 0), MakamColors.sandDim);

    // Qibla needle
    canvas.rotate(qiblaBearingDeg * math.pi / 180.0);
    final needle = Path()
      ..moveTo(0, -radius + 42)
      ..lineTo(-10, 12)
      ..lineTo(0, 0)
      ..lineTo(10, 12)
      ..close();
    canvas.drawPath(needle, Paint()..color = MakamColors.gold);

    canvas.restore();

    canvas.drawCircle(center, 6, Paint()..color = MakamColors.white);
  }

  void _drawLabel(Canvas canvas, String text, Offset offset, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassPainter old) {
    return old.headingDeg != headingDeg ||
        old.qiblaBearingDeg != qiblaBearingDeg;
  }
}
