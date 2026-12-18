import 'dart:math' as math;

class QiblaCalculator {
  static const double kaabaLat = 21.4225;
  static const double kaabaLon = 39.8262;
  static const double _earthRadiusKm = 6371.0;

  /// Initial great-circle bearing in degrees clockwise from true North [0, 360).
  static double bearingDegrees({required double lat, required double lon}) {
    final phi1 = _degToRad(lat);
    final phi2 = _degToRad(kaabaLat);
    final dLambda = _degToRad(kaabaLon - lon);

    final y = math.sin(dLambda) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLambda);

    final theta = math.atan2(y, x);
    return (_radToDeg(theta) + 360.0) % 360.0;
  }

  /// Great-circle Haversine distance in kilometers to the Kaaba.
  static double distanceKm({required double lat, required double lon}) {
    final dLat = _degToRad(kaabaLat - lat);
    final dLon = _degToRad(kaabaLon - lon);
    final rLat1 = _degToRad(lat);
    final rLat2 = _degToRad(kaabaLat);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rLat1) *
            math.cos(rLat2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;
}
