import 'package:flutter/material.dart';
import 'package:listku/utils/app_colors.dart';

enum TimeAtmosphere {
  morning,
  day,
  evening,
  night;

  static TimeAtmosphere fromHour(int hour) {
    if (hour >= 5 && hour < 11) return TimeAtmosphere.morning;
    if (hour >= 11 && hour < 15) return TimeAtmosphere.day;
    if (hour >= 15 && hour < 18) return TimeAtmosphere.evening;
    return TimeAtmosphere.night;
  }

  String get greeting {
    switch (this) {
      case TimeAtmosphere.morning:
        return 'Selamat Pagi!';
      case TimeAtmosphere.day:
        return 'Selamat Siang!';
      case TimeAtmosphere.evening:
        return 'Selamat Sore!';
      case TimeAtmosphere.night:
        return 'Selamat Malam!';
    }
  }

  String get label {
    switch (this) {
      case TimeAtmosphere.morning:
        return 'Suasana Pagi';
      case TimeAtmosphere.day:
        return 'Suasana Siang';
      case TimeAtmosphere.evening:
        return 'Suasana Sore';
      case TimeAtmosphere.night:
        return 'Suasana Malam';
    }
  }

  IconData get icon {
    switch (this) {
      case TimeAtmosphere.morning:
        return Icons.wb_sunny_outlined;
      case TimeAtmosphere.day:
        return Icons.wb_sunny_rounded;
      case TimeAtmosphere.evening:
        return Icons.wb_twilight_rounded;
      case TimeAtmosphere.night:
        return Icons.nights_stay_rounded;
    }
  }

  Color get badgeBackground {
    switch (this) {
      case TimeAtmosphere.morning:
      case TimeAtmosphere.day:
        return const Color(0xFFFEF3C7);
      case TimeAtmosphere.evening:
        return const Color(0xFFFFEDD5);
      case TimeAtmosphere.night:
        return const Color(0xFF163529);
    }
  }

  Color get badgeForeground {
    switch (this) {
      case TimeAtmosphere.morning:
      case TimeAtmosphere.day:
        return const Color(0xFFB45309);
      case TimeAtmosphere.evening:
        return const Color(0xFFC2410C);
      case TimeAtmosphere.night:
        return const Color(0xFFFDE68A);
    }
  }

  List<Color> get skyGradient {
    switch (this) {
      case TimeAtmosphere.morning:
        return const [
          Color(0xFF14532D),
          Color(0xFF1F6E3D),
          Color(0xFF2E8B57),
        ];
      case TimeAtmosphere.day:
        return const [
          Color(0xFF155E34),
          Color(0xFF1E7E45),
          Color(0xFF2D9C5A),
        ];
      case TimeAtmosphere.evening:
        return const [
          Color(0xFF13482B),
          Color(0xFF21623B),
          Color(0xFF7B4E23),
        ];
      case TimeAtmosphere.night:
        return const [
          Color(0xFF0A1D16),
          Color(0xFF113527),
          Color(0xFF1A4D38),
        ];
    }
  }

  List<BoxShadow> get cardShadow {
    if (this == TimeAtmosphere.night) {
      return [
        BoxShadow(
          color: const Color(0xFF0A1D16).withValues(alpha: 0.34),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ];
    }
    return AppColors.heroShadow;
  }
}

class DashboardSkyBackground extends StatelessWidget {
  final TimeAtmosphere atmosphere;

  const DashboardSkyBackground({
    super.key,
    required this.atmosphere,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SkyAtmospherePainter(atmosphere),
      size: Size.infinite,
    );
  }
}

class _SkyAtmospherePainter extends CustomPainter {
  final TimeAtmosphere atmosphere;

  _SkyAtmospherePainter(this.atmosphere);

  @override
  void paint(Canvas canvas, Size size) {
    if (atmosphere == TimeAtmosphere.night) {
      _paintNightSky(canvas, size);
    } else if (atmosphere == TimeAtmosphere.evening) {
      _paintEveningSky(canvas, size);
    } else {
      _paintDaySky(canvas, size);
    }
  }

  void _paintDaySky(Canvas canvas, Size size) {
    final sunCenter = Offset(size.width * 0.85, size.height * 0.35);

    final outerGlow = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.14);
    final innerGlow = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.22);
    final sunPaint = Paint()
      ..color = const Color(0xFFFCD34D).withValues(alpha: 0.92);

    canvas.drawCircle(sunCenter, 58, outerGlow);
    canvas.drawCircle(sunCenter, 36, innerGlow);
    canvas.drawCircle(sunCenter, 20, sunPaint);

    final rayPaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.55)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    const rayDirections = [
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
      Offset(0, -1),
      Offset(0.707, 0.707),
      Offset(-0.707, 0.707),
      Offset(0.707, -0.707),
      Offset(-0.707, -0.707),
    ];

    for (final dir in rayDirections) {
      canvas.drawLine(
        sunCenter + dir * 25,
        sunCenter + dir * 32,
        rayPaint,
      );
    }

    _drawCloud(canvas, Offset(size.width * 0.62, size.height * 0.24), 1.0);
    _drawCloud(canvas, Offset(size.width * 0.76, size.height * 0.62), 0.75);
  }

  void _paintEveningSky(Canvas canvas, Size size) {
    final sunCenter = Offset(size.width * 0.85, size.height * 0.42);

    canvas.drawCircle(
      sunCenter,
      62,
      Paint()..color = const Color(0xFFFDBA74).withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      sunCenter,
      36,
      Paint()..color = const Color(0xFFFB923C).withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      sunCenter,
      20,
      Paint()..color = const Color(0xFFFDBA74).withValues(alpha: 0.9),
    );

    _drawCloud(canvas, Offset(size.width * 0.64, size.height * 0.25), 0.95);
  }

  void _paintNightSky(Canvas canvas, Size size) {
    final moonCenter = Offset(size.width * 0.85, size.height * 0.35);

    canvas.drawCircle(
      moonCenter,
      56,
      Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.08),
    );
    canvas.drawCircle(
      moonCenter,
      34,
      Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.16),
    );

    final fullMoon = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: 20));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: moonCenter + const Offset(8, -5),
          radius: 17,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, fullMoon, cutout);
    canvas.drawPath(
      crescent,
      Paint()..color = const Color(0xFFFEF3C7),
    );

    const starDots = [
      (0.46, 0.16, 1.5, 0.55),
      (0.55, 0.28, 2.0, 0.75),
      (0.64, 0.14, 1.4, 0.45),
      (0.71, 0.26, 1.8, 0.70),
      (0.76, 0.12, 1.3, 0.45),
      (0.92, 0.16, 1.6, 0.60),
      (0.68, 0.48, 1.5, 0.50),
      (0.76, 0.56, 2.0, 0.70),
      (0.92, 0.55, 1.4, 0.50),
      (0.52, 0.54, 1.3, 0.38),
      (0.84, 0.64, 1.4, 0.40),
    ];

    for (final (fx, fy, r, alpha) in starDots) {
      canvas.drawCircle(
        Offset(size.width * fx, size.height * fy),
        r,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }

    _drawSparkleStar(
      canvas,
      Offset(size.width * 0.61, size.height * 0.37),
      6.5,
      0.85,
    );
    _drawSparkleStar(
      canvas,
      Offset(size.width * 0.75, size.height * 0.21),
      5.0,
      0.75,
    );
    _drawSparkleStar(
      canvas,
      Offset(size.width * 0.91, size.height * 0.49),
      4.5,
      0.65,
    );
  }

  void _drawCloud(Canvas canvas, Offset origin, double scale) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.09);
    canvas.drawCircle(origin, 14 * scale, paint);
    canvas.drawCircle(
      origin + Offset(15 * scale, 2 * scale),
      11 * scale,
      paint,
    );
    canvas.drawCircle(
      origin + Offset(-13 * scale, 3 * scale),
      10 * scale,
      paint,
    );
  }

  void _drawSparkleStar(
    Canvas canvas,
    Offset center,
    double radius,
    double alpha,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFFEF9C3).withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(covariant _SkyAtmospherePainter oldDelegate) =>
      oldDelegate.atmosphere != atmosphere;
}
