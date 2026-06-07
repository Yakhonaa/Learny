import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/screens/lesson_detail_screen.dart';
import 'package:learny/services/test_score_store.dart';

const double kTimelineLeftMargin = 40;
const double kBubbleSize = 50;
const double kLineWidth = 3;
const double kHeaderLeftGap = 12;
const double kHeaderPadding = 20;
const double kTimelineCornerRadius = 80;
const double kTimelineTopLineSpacingFactor = 0.45;
const double kHeaderBorderRadius = 12;
const double kProgressRingRadius = 14;
const double kProgressRingWidth = 3.5;
const Color kTimelineBlue = Color(0xFF1565C0);
const Color kProgressRingGrey = Color(0xFFBDBDBD);
const Color kProgressRingGreen = Color(0xFF43A047);
const Color kHeaderBackground = Color(0xFFE3F2FD);

double lessonSpacing(int lessonCount, double height) {
  return (height - kBubbleSize * lessonCount) / (lessonCount + 1);
}

double bubbleCenterY(int index, int lessonCount, double height) {
  final spacing = lessonSpacing(lessonCount, height);
  final visualIndex = lessonCount - 1 - index;
  return spacing + kBubbleSize / 2 + visualIndex * (spacing + kBubbleSize);
}

double sectorTopHorizontalY(int lessonCount, double height) {
  return lessonSpacing(lessonCount, height) * kTimelineTopLineSpacingFactor;
}

double sectorLineBottom(int lessonCount, double height) {
  if (lessonCount == 0) {
    return 0;
  }
  final spacing = lessonSpacing(lessonCount, height);
  final bottomCenterY = bubbleCenterY(0, lessonCount, height);
  return bottomCenterY + kBubbleSize / 2 + spacing;
}

class SectorTimeline extends StatelessWidget {
  const SectorTimeline({
    super.key,
    required this.sector,
    required this.lessons,
    required this.height,
    required this.testProgress,
    this.onLessonOpened,
  });

  final int sector;
  final List<LessonEntry> lessons;
  final double height;
  final Map<String, double> testProgress;
  final VoidCallback? onLessonOpened;

  Future<void> _openLesson(BuildContext context, LessonEntry lesson) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonDetailScreen(
          sector: sector,
          lesson: lesson,
        ),
      ),
    );
    onLessonOpened?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            painter: SectorTimelinePainter(
              lessons: lessons,
              testProgress: testProgress,
              sector: sector,
            ),
            size: Size.infinite,
          ),
          for (var i = 0; i < lessons.length; i++)
            Positioned(
              top: bubbleCenterY(i, lessons.length, height) - kBubbleSize / 2,
              left: kTimelineLeftMargin,
              right: 16,
              child: _LessonRow(
                lesson: lessons[i],
                onTap: () => _openLesson(context, lessons[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.onTap,
  });

  final LessonEntry lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: kBubbleSize,
            height: kBubbleSize,
          ),
          const SizedBox(width: kHeaderLeftGap),
          Expanded(
            child: SizedBox(
              height: kBubbleSize,
              child: OverflowBox(
                maxHeight: double.infinity,
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.all(kHeaderPadding),
                  decoration: BoxDecoration(
                    color: kHeaderBackground,
                    borderRadius: BorderRadius.circular(kHeaderBorderRadius),
                  ),
                  child: Text(
                    lesson.header,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectorTimelinePainter extends CustomPainter {
  SectorTimelinePainter({
    required this.lessons,
    required this.testProgress,
    required this.sector,
  });

  final List<LessonEntry> lessons;
  final Map<String, double> testProgress;
  final int sector;

  @override
  void paint(Canvas canvas, Size size) {
    final lineX = kTimelineLeftMargin + kBubbleSize / 2;

    final linePaint = Paint()
      ..color = kTimelineBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = kLineWidth
      ..strokeCap = StrokeCap.round;

    if (lessons.isEmpty) {
      return;
    }

    final topHorizontalY = sectorTopHorizontalY(lessons.length, size.height);
    final lineBottom = sectorLineBottom(lessons.length, size.height);
    final cornerRadius = math.min(
      kTimelineCornerRadius,
      math.min(
        topHorizontalY,
        (lineBottom - topHorizontalY) / 2,
      ),
    );

    _drawTimelinePath(
      canvas: canvas,
      lineX: lineX,
      topY: topHorizontalY,
      bottomY: lineBottom,
      rightX: size.width,
      cornerRadius: cornerRadius,
      paint: linePaint,
    );

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = kTimelineBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = kLineWidth;

    for (var i = 0; i < lessons.length; i++) {
      final centerY = bubbleCenterY(i, lessons.length, size.height);
      final center = Offset(lineX, centerY);

      canvas.drawCircle(center, kBubbleSize / 2, fillPaint);
      canvas.drawCircle(center, kBubbleSize / 2, strokePaint);

      if (lessons[i].hasTest) {
        _drawTestProgressRing(
          canvas,
          center,
          testProgress[lessonScoreKey(sector, lessons[i].lesson)],
        );
      }
    }
  }

  void _drawTimelinePath({
    required Canvas canvas,
    required double lineX,
    required double topY,
    required double bottomY,
    required double rightX,
    required double cornerRadius,
    required Paint paint,
  }) {
    if (cornerRadius <= 0) {
      canvas.drawLine(Offset(lineX, topY), Offset(lineX, bottomY), paint);
      canvas.drawLine(Offset(lineX, topY), Offset(rightX, topY), paint);
      return;
    }

    canvas.drawLine(
      Offset(lineX + cornerRadius, topY),
      Offset(rightX, topY),
      paint,
    );

    final arcRect = Rect.fromLTWH(
      lineX,
      topY,
      cornerRadius * 2,
      cornerRadius * 2,
    );
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      -math.pi / 2,
      false,
      paint,
    );

    canvas.drawLine(
      Offset(lineX, topY + cornerRadius),
      Offset(lineX, bottomY),
      paint,
    );
  }

  void _drawTestProgressRing(
    Canvas canvas,
    Offset center,
    double? progress,
  ) {
    final rect = Rect.fromCircle(
      center: center,
      radius: kProgressRingRadius,
    );

    final backgroundPaint = Paint()
      ..color = kProgressRingGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = kProgressRingWidth;

    canvas.drawCircle(center, kProgressRingRadius, backgroundPaint);

    if (progress == null || progress <= 0) {
      return;
    }

    final progressPaint = Paint()
      ..color = kProgressRingGreen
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
  bool shouldRepaint(covariant SectorTimelinePainter oldDelegate) {
    return oldDelegate.lessons != lessons ||
        oldDelegate.testProgress != testProgress ||
        oldDelegate.sector != sector;
  }
}
