import 'dart:math' as math;
import 'package:flutter/material.dart';

class SparklineChart extends StatelessWidget {
  final List<double> points;
  final Color color;
  final double strokeWidth;
  final bool showGradientFill;
  final double? referenceLine;

  const SparklineChart({
    super.key,
    required this.points,
    required this.color,
    this.strokeWidth = 1.8,
    this.showGradientFill = false,
    this.referenceLine,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SparklinePainter(
        points: points,
        color: color,
        strokeWidth: strokeWidth,
        showGradientFill: showGradientFill,
        referenceLine: referenceLine,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> points;
  final Color color;
  final double strokeWidth;
  final bool showGradientFill;
  final double? referenceLine;

  _SparklinePainter({
    required this.points,
    required this.color,
    required this.strokeWidth,
    required this.showGradientFill,
    this.referenceLine,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 0 || size.height <= 0) return;

    double minVal = points.reduce(math.min);
    double maxVal = points.reduce(math.max);
    if (referenceLine != null) {
      minVal = math.min(minVal, referenceLine!);
      maxVal = math.max(maxVal, referenceLine!);
    }
    final range = (maxVal - minVal).abs();
    final safeRange = range < 1e-6 ? 1.0 : range;

    double yFor(double val) {
      final normalized = (val - minVal) / safeRange;
      const padding = 2.0;
      return size.height - padding - (normalized * (size.height - padding * 2));
    }

    if (referenceLine != null) {
      final refY = yFor(referenceLine!);
      final refPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      const dashWidth = 4.0;
      const dashSpace = 4.0;
      double startX = 0;
      while (startX < size.width) {
        canvas.drawLine(
          Offset(startX, refY),
          Offset(math.min(startX + dashWidth, size.width), refY),
          refPaint,
        );
        startX += dashWidth + dashSpace;
      }
    }

    final path = Path();
    final stepX = size.width / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = yFor(points[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = (i - 1) * stepX;
        final prevY = yFor(points[i - 1]);
        final midX = (prevX + x) / 2;
        path.cubicTo(midX, prevY, midX, y, x, y);
      }
    }

    if (showGradientFill) {
      final fillPath = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, linePaint);

    if (showGradientFill) {
      final lastX = (points.length - 1) * stepX;
      final lastY = yFor(points.last);
      canvas.drawCircle(
        Offset(lastX, lastY),
        4.5,
        Paint()..color = color.withValues(alpha: 0.28),
      );
      canvas.drawCircle(
        Offset(lastX, lastY),
        2.5,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.color != color ||
        oldDelegate.points.length != points.length ||
        (points.isNotEmpty &&
            oldDelegate.points.isNotEmpty &&
            oldDelegate.points.last != points.last);
  }
}
