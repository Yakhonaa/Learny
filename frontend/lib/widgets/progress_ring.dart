import 'dart:math' as math;

import 'package:flutter/material.dart';

const double kProgressRingRadius = 14;
const double kProgressRingWidth = 3.5;
const Color kProgressRingGrey = Color.fromRGBO(225, 225, 245, 1);
const Color kProgressRingGreen = Color.fromRGBO(0, 230, 118, 1);

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = kProgressRingRadius * 2,
    this.trackColor,
    this.progressColor,
  });

  final double progress;
  final double size;
  final Color? trackColor;
  final Color? progressColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: ProgressRingPainter(
          progress: progress,
          trackColor: trackColor ?? kProgressRingGrey,
          progressColor: progressColor ?? kProgressRingGreen,
        ),
      ),
    );
  }
}

class ProgressRingPainter extends CustomPainter {
  ProgressRingPainter({
    required this.progress,
    this.trackColor = kProgressRingGrey,
    this.progressColor = kProgressRingGreen,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  static void paintRing(
    Canvas canvas,
    Offset center,
    double? progress, {
    Color trackColor = kProgressRingGrey,
    Color progressColor = kProgressRingGreen,
  }) {
    final rect = Rect.fromCircle(
      center: center,
      radius: kProgressRingRadius,
    );

    final backgroundPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = kProgressRingWidth;

    canvas.drawCircle(center, kProgressRingRadius, backgroundPaint);

    if (progress == null || progress <= 0) {
      return;
    }

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = kProgressRingWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    paintRing(
      canvas,
      Offset(size.width / 2, size.height / 2),
      progress,
      trackColor: trackColor,
      progressColor: progressColor,
    );
  }

  @override
  bool shouldRepaint(covariant ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
