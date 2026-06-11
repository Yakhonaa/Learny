import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/screens/lesson_detail_screen.dart';
import 'package:learny/services/test_score_store.dart';
import 'package:learny/theme/app_colors.dart';
import 'package:learny/widgets/progress_ring.dart';

const double kTimelineLeftMargin = 40;
const double kBubbleSize = 50;
const double kLineWidth = 6;
const double kHeaderLeftGap = 12;
const double kHeaderPadding = 12;
const double kTimelineCornerRadius = 80;
/// Horizontal run-out past the viewport edge so the next-sector bend stays
/// off-screen while viewing the current sector.
const double kSectorHorizontalExtension = kTimelineCornerRadius;
const double kTimelineTopLineSpacingFactor = 0.45;
/// Shifts the entire timeline drawing (line, bubbles, lesson rows) downward.
const double kTimelineVerticalOffset = 20;
const double kHeaderBorderRadius = 12;
const Color kHeaderBackground = Color(0xFFE3F2FD);
/// Negative values shift lesson title rows above their timeline bubble.
const double kLessonRowVerticalOffset = -10;

double lessonSpacing(int lessonCount, double height) {
  return (height - kBubbleSize * lessonCount) / (lessonCount + 1);
}

double bubbleCenterY(int index, int lessonCount, double height) {
  final spacing = lessonSpacing(lessonCount, height);
  final visualIndex = lessonCount - 1 - index;
  return kTimelineVerticalOffset +
      spacing +
      kBubbleSize / 2 +
      visualIndex * (spacing + kBubbleSize);
}

double lessonRowTop(int index, int lessonCount, double height) {
  return bubbleCenterY(index, lessonCount, height) -
      kBubbleSize / 2 +
      kLessonRowVerticalOffset;
}

double sectorTopHorizontalY(int lessonCount, double height) {
  return kTimelineVerticalOffset +
      lessonSpacing(lessonCount, height) * kTimelineTopLineSpacingFactor;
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
              top: lessonRowTop(i, lessons.length, height),
              left: kTimelineLeftMargin,
              right: 16,
              child: LessonTimelineRow(
                lesson: lessons[i],
                isLocked: !isLessonUnlocked(
                  SectorLessons(
                    sector: sector,
                    lessonCount: lessons.length,
                    lessons: lessons,
                  ),
                  i,
                  testProgress,
                ),
                onTap: () => _openLesson(context, lessons[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class LessonTimelineRow extends StatelessWidget {
  const LessonTimelineRow({
    super.key,
    required this.lesson,
    required this.onTap,
    this.isLocked = false,
  });

  final LessonEntry lesson;
  final VoidCallback? onTap;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final textColor = isLocked
        ? kHeaderTextColor.withValues(alpha: 0.45)
        : kHeaderTextColor;

    return Opacity(
      opacity: isLocked ? 0.55 : 1,
      child: GestureDetector(
        onTap: isLocked ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              width: kBubbleSize,
              height: kBubbleSize,
            ),
            const SizedBox(width: kHeaderLeftGap),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: kBubbleSize),
                padding: const EdgeInsets.all(kHeaderPadding),
                decoration: BoxDecoration(
                  color: isLocked
                      ? kHeaderBackground.withValues(alpha: 0.65)
                      : kHeaderBackground,
                  borderRadius: BorderRadius.circular(kHeaderBorderRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      lesson.header,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: textColor,
                          ),
                    ),
                    if (lesson.type.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        lesson.type,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: textColor.withValues(alpha: 0.7),
                                ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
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
        ProgressRingPainter.paintRing(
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

  @override
  bool shouldRepaint(covariant SectorTimelinePainter oldDelegate) {
    return oldDelegate.lessons != lessons ||
        oldDelegate.testProgress != testProgress ||
        oldDelegate.sector != sector;
  }
}
