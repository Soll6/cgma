import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// CGMA identity mark: gear + leaf, ported from the Stitch SVG artwork.
class CgmaLogo extends StatelessWidget {
  const CgmaLogo({super.key, this.size = 42, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CgmaLogoPainter(onDark: onDark)),
    );
  }
}

class _CgmaLogoPainter extends CustomPainter {
  _CgmaLogoPainter({required this.onDark});

  final bool onDark;

  static const _gearPoints = <Offset>[
    Offset(21, 4), Offset(27, 4), Offset(28.2, 8.2), Offset(31.5, 9.8),
    Offset(35.4, 7.7), Offset(39.6, 11.9), Offset(37.5, 15.8), Offset(39.1, 19.1),
    Offset(43.3, 20.3), Offset(43.3, 26.3), Offset(39.1, 27.5), Offset(37.5, 30.8),
    Offset(39.6, 34.7), Offset(35.4, 38.9), Offset(31.5, 36.8), Offset(28.2, 38.4),
    Offset(27, 42.6), Offset(21, 42.6), Offset(19.8, 38.4), Offset(16.5, 36.8),
    Offset(12.6, 38.9), Offset(8.4, 34.7), Offset(10.5, 30.8), Offset(8.9, 27.5),
    Offset(4.7, 26.3), Offset(4.7, 20.3), Offset(8.9, 19.1), Offset(10.5, 15.8),
    Offset(8.4, 11.9), Offset(12.6, 7.7), Offset(16.5, 9.8), Offset(19.8, 8.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 48.0;
    canvas.save();
    canvas.scale(scale);
    final stroke = onDark ? CgmaColors.inversePrimary : CgmaColors.primary;

    final gear = Path();
    for (var i = 0; i < _gearPoints.length; i++) {
      final p = _gearPoints[i];
      if (i == 0) {
        gear.moveTo(p.dx, p.dy);
      } else {
        gear.lineTo(p.dx, p.dy);
      }
    }
    gear.close();
    canvas.drawPath(
      gear,
      Paint()
        ..color = onDark ? CgmaColors.inverseSurface : CgmaColors.surfaceContainerHigh
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      gear,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );

    if (!onDark) {
      canvas.drawCircle(
        const Offset(24, 23.3),
        8.5,
        Paint()..color = Colors.white,
      );
    }
    canvas.drawCircle(
      const Offset(24, 23.3),
      8.5,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final leaf = Path()
      ..moveTo(24, 29)
      ..cubicTo(24, 29, 31.5, 25.5, 31.5, 18.5)
      ..cubicTo(31.5, 16.5, 30.5, 15, 30.5, 15)
      ..cubicTo(30.5, 15, 24, 15.8, 20.8, 19.8)
      ..cubicTo(18.2, 23, 19.5, 27.5, 24, 29)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()..color = onDark ? CgmaColors.inversePrimary : CgmaColors.primaryContainer,
    );
    final vein = Path()
      ..moveTo(22, 27.8)
      ..cubicTo(24.2, 24.8, 27, 21.8, 29.5, 18.2);
    canvas.drawPath(
      vein,
      Paint()
        ..color = onDark ? CgmaColors.inverseSurface : CgmaColors.secondaryContainer
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CgmaLogoPainter oldDelegate) => oldDelegate.onDark != onDark;
}
