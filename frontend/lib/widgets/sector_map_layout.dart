import 'dart:math' as math;
import 'dart:ui';

import 'package:learny/models/lesson.dart';
import 'package:learny/widgets/sector_timeline.dart';

class LessonNodeLayout {
  const LessonNodeLayout({
    required this.lesson,
    required this.lessonIndex,
    required this.center,
    required this.rowTop,
  });

  final LessonEntry lesson;
  final int lessonIndex;
  final Offset center;
  final double rowTop;
}

class SectorLayout {
  const SectorLayout({
    required this.sector,
    required this.lessons,
    required this.origin,
    required this.lineX,
    required this.topY,
    required this.bottomY,
    required this.cornerRadius,
    required this.lessonNodes,
    required this.exitX,
    required this.exitY,
  });

  final int sector;
  final List<LessonEntry> lessons;
  final Offset origin;
  final double lineX;
  final double topY;
  final double bottomY;
  final double cornerRadius;
  final List<LessonNodeLayout> lessonNodes;
  final double exitX;
  final double exitY;

  Offset get entryBottom => Offset(lineX, origin.dy + bottomY);

  Offset cameraOffset() => Offset(-origin.dx, -origin.dy);
}

class SectorMapLayout {
  const SectorMapLayout({
    required this.sectors,
    required this.viewportWidth,
    required this.viewportHeight,
  });

  final List<SectorLayout> sectors;
  final double viewportWidth;
  final double viewportHeight;

  double get mapWidth {
    if (sectors.isEmpty) {
      return viewportWidth;
    }
    return sectors.last.exitX + 32;
  }

  double get mapHeight {
    if (sectors.isEmpty) {
      return viewportHeight;
    }
    final minY = sectors.map((sector) => sector.origin.dy).reduce(math.min);
    return viewportHeight - minY;
  }

  SectorLayout sectorAt(int index) => sectors[index];

  Offset cameraOffsetFor(int index) => sectors[index].cameraOffset();

  Offset cameraOffsetBetween(int fromIndex, int toIndex, double t) {
    final from = cameraOffsetFor(fromIndex);
    final to = cameraOffsetFor(toIndex);
    return Offset.lerp(from, to, t.clamp(0.0, 1.0))!;
  }

  double cameraStrideDx(int fromIndex, int toIndex) {
    return (cameraOffsetFor(toIndex) - cameraOffsetFor(fromIndex)).dx.abs();
  }

  Offset cameraStride(int fromIndex, int toIndex) {
    return cameraOffsetFor(toIndex) - cameraOffsetFor(fromIndex);
  }
}

SectorMapLayout buildSectorMapLayout({
  required List<SectorLessons> sectors,
  required double viewportWidth,
  required double viewportHeight,
}) {
  final lineXLocal = kTimelineLeftMargin + kBubbleSize / 2;
  final layouts = <SectorLayout>[];

  for (var i = 0; i < sectors.length; i++) {
    final sectorData = sectors[i];
    final lessons = sectorData.lessons;
    final topY = sectorTopHorizontalY(lessons.length, viewportHeight);
    final bottomY = sectorLineBottom(lessons.length, viewportHeight);
    final cornerRadius = lessons.isEmpty
        ? 0.0
        : math.min(
            kTimelineCornerRadius,
            math.min(
              topY,
              (bottomY - topY) / 2,
            ),
          );

    final origin = i == 0
        ? Offset.zero
        : _originForNextSector(
            previous: layouts[i - 1],
            bottomY: bottomY,
          );

    final lineX = origin.dx + lineXLocal;
    final lessonNodes = <LessonNodeLayout>[
      for (var lessonIndex = 0; lessonIndex < lessons.length; lessonIndex++)
        LessonNodeLayout(
          lesson: lessons[lessonIndex],
          lessonIndex: lessonIndex,
          center: Offset(
            lineX,
            origin.dy + bubbleCenterY(lessonIndex, lessons.length, viewportHeight),
          ),
          rowTop: origin.dy +
              lessonRowTop(lessonIndex, lessons.length, viewportHeight),
        ),
    ];

    layouts.add(
      SectorLayout(
        sector: sectorData.sector,
        lessons: lessons,
        origin: origin,
        lineX: lineX,
        topY: topY,
        bottomY: bottomY,
        cornerRadius: cornerRadius,
        lessonNodes: lessonNodes,
        exitX: origin.dx + viewportWidth + kSectorHorizontalExtension,
        exitY: origin.dy + topY,
      ),
    );
  }

  return SectorMapLayout(
    sectors: layouts,
    viewportWidth: viewportWidth,
    viewportHeight: viewportHeight,
  );
}

Offset _originForNextSector({
  required SectorLayout previous,
  required double bottomY,
}) {
  final lineXLocal = kTimelineLeftMargin + kBubbleSize / 2;
  final connectorHeight = kTimelineCornerRadius * 2;
  final originY = previous.exitY - connectorHeight - bottomY;
  final originX = previous.exitX - lineXLocal;
  return Offset(originX, originY);
}
