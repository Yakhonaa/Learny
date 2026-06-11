import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/screens/lesson_detail_screen.dart';
import 'package:learny/services/test_score_store.dart';
import 'package:learny/theme/app_colors.dart';
import 'package:learny/widgets/progress_ring.dart';
import 'package:learny/widgets/sector_map_layout.dart';
import 'package:learny/widgets/sector_timeline.dart';

class MultiSectorTimeline extends StatefulWidget {
  const MultiSectorTimeline({
    super.key,
    required this.sectors,
    required this.viewportWidth,
    required this.viewportHeight,
    required this.testProgress,
    this.onLessonOpened,
    this.onSectorIndexChanged,
  });

  final List<SectorLessons> sectors;
  final double viewportWidth;
  final double viewportHeight;
  final Map<String, double> testProgress;
  final VoidCallback? onLessonOpened;
  final ValueChanged<int>? onSectorIndexChanged;

  @override
  State<MultiSectorTimeline> createState() => _MultiSectorTimelineState();
}

class _MultiSectorTimelineState extends State<MultiSectorTimeline>
    with SingleTickerProviderStateMixin {
  static const Duration _snapDuration = Duration(milliseconds: 600);

  late SectorMapLayout _layout;
  late AnimationController _snapController;
  Animation<Offset>? _snapAnimation;

  int _sectorIndex = 0;
  int? _snapTargetIndex;

  @override
  void initState() {
    super.initState();
    _layout = _buildLayout();
    _snapController = AnimationController(vsync: this, duration: _snapDuration);
    _snapController.addStatusListener(_onSnapStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onSectorIndexChanged?.call(_sectorIndex);
    });
  }

  @override
  void didUpdateWidget(covariant MultiSectorTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sectors != widget.sectors ||
        oldWidget.viewportWidth != widget.viewportWidth ||
        oldWidget.viewportHeight != widget.viewportHeight) {
      _layout = _buildLayout();
      _sectorIndex = _sectorIndex.clamp(0, _layout.sectors.length - 1);
      _snapTargetIndex = null;
      _snapAnimation = null;
    }
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  SectorMapLayout _buildLayout() {
    return buildSectorMapLayout(
      sectors: widget.sectors,
      viewportWidth: widget.viewportWidth,
      viewportHeight: widget.viewportHeight,
    );
  }

  void _onSnapStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _snapTargetIndex == null) {
      return;
    }

    setState(() {
      _sectorIndex = _snapTargetIndex!;
      _snapTargetIndex = null;
      _snapAnimation = null;
    });
    _snapController.reset();
    widget.onSectorIndexChanged?.call(_sectorIndex);
  }

  Offset get _restOffset => _layout.cameraOffsetFor(_sectorIndex);

  bool get _canGoNext => _sectorIndex < _layout.sectors.length - 1;

  bool get _canGoPrevious => _sectorIndex > 0;

  bool get _isAnimating => _snapController.isAnimating;

  void _goToSector(int targetIndex) {
    if (_isAnimating || targetIndex == _sectorIndex) {
      return;
    }
    if (targetIndex < 0 || targetIndex >= _layout.sectors.length) {
      return;
    }
    if (targetIndex > _sectorIndex && !_canAdvanceToNextSector()) {
      return;
    }

    _startSnapAnimation(
      begin: _layout.cameraOffsetFor(_sectorIndex),
      end: _layout.cameraOffsetFor(targetIndex),
      targetIndex: targetIndex,
    );
  }

  void _startSnapAnimation({
    required Offset begin,
    required Offset end,
    required int targetIndex,
  }) {
    final distance = (end - begin).distance;
    final maxStride = _maxSectorStride().distance;
    final durationMs = (distance <= 0 || maxStride <= 0)
        ? 0
        : (_snapDuration.inMilliseconds * (distance / maxStride))
            .clamp(350, _snapDuration.inMilliseconds)
            .round();

    _snapController.duration = Duration(milliseconds: durationMs);
    _snapTargetIndex = targetIndex;
    _snapAnimation = Tween<Offset>(begin: begin, end: end).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic),
    );

    if (durationMs == 0) {
      setState(() {
        _sectorIndex = targetIndex;
        _snapTargetIndex = null;
        _snapAnimation = null;
      });
      widget.onSectorIndexChanged?.call(_sectorIndex);
      return;
    }

    _snapController.forward(from: 0);
  }

  Offset _maxSectorStride() {
    if (_canGoNext) {
      return _layout.cameraStride(_sectorIndex, _sectorIndex + 1);
    }
    if (_canGoPrevious) {
      return _layout.cameraStride(_sectorIndex, _sectorIndex - 1);
    }
    return const Offset(1, 1);
  }

  bool _isLessonLocked(SectorLessons sector, int lessonIndex) {
    return !isLessonUnlocked(sector, lessonIndex, widget.testProgress);
  }

  bool _canAdvanceToNextSector() {
    if (!_canGoNext || _isAnimating) {
      return false;
    }

    final currentSector = _layout.sectors[_sectorIndex];
    return isSectorFullyComplete(
      currentSector.sector,
      currentSector.lessons,
      widget.testProgress,
    );
  }

  Future<void> _openLesson(
    SectorLessons sector,
    LessonEntry lesson,
    int lessonIndex,
  ) async {
    if (_isLessonLocked(sector, lessonIndex)) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonDetailScreen(
          sector: sector.sector,
          lesson: lesson,
        ),
      ),
    );
    widget.onLessonOpened?.call();
  }

  List<Widget> _buildLessonRows({
    required List<int> sectorIndices,
    required Offset offset,
  }) {
    final rowWidth = widget.viewportWidth - kTimelineLeftMargin - 16;

    return [
      for (final sectorIdx in sectorIndices)
        for (final node in _layout.sectors[sectorIdx].lessonNodes)
          Positioned(
            top: node.rowTop + offset.dy,
            left: _layout.sectors[sectorIdx].origin.dx +
                kTimelineLeftMargin +
                offset.dx,
            width: rowWidth,
            child: LessonTimelineRow(
              lesson: node.lesson,
              isLocked: _isLessonLocked(
                widget.sectors[sectorIdx],
                node.lessonIndex,
              ),
              onTap: () => _openLesson(
                widget.sectors[sectorIdx],
                node.lesson,
                node.lessonIndex,
              ),
            ),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_layout.sectors.isEmpty) {
      return const Center(child: Text('No lessons found.'));
    }

    final canAdvance = _canAdvanceToNextSector();
    final canRetreat = _canGoPrevious && !_isAnimating;
    final disabledNavColor = kHeaderTextColor.withValues(alpha: 0.35);

    return SizedBox(
      width: widget.viewportWidth,
      height: widget.viewportHeight,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _snapController,
              builder: (context, paintChild) {
                final offset = _snapAnimation?.value ?? _restOffset;
                return Transform.translate(
                  offset: offset,
                  child: paintChild,
                );
              },
              child: RepaintBoundary(
                child: SizedBox(
                  width: _layout.mapWidth,
                  height: _layout.mapHeight,
                  child: CustomPaint(
                    size: Size(_layout.mapWidth, _layout.mapHeight),
                    painter: MultiSectorTimelinePainter(
                      layout: _layout,
                      testProgress: widget.testProgress,
                    ),
                    isComplex: true,
                    willChange: false,
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _snapController,
              builder: (context, _) {
                final offset = _snapAnimation?.value ?? _restOffset;
                final sectorIndices = _snapController.isAnimating &&
                        _snapTargetIndex != null
                    ? <int>{_sectorIndex, _snapTargetIndex!}.toList()
                    : <int>[_sectorIndex];

                return Stack(
                  clipBehavior: Clip.none,
                  children: _buildLessonRows(
                    sectorIndices: sectorIndices,
                    offset: offset,
                  ),
                );
              },
            ),
            Positioned(
              top: 0,
              left: 0,
              child: IconButton(
                tooltip: 'Previous sector',
                onPressed:
                    canRetreat ? () => _goToSector(_sectorIndex - 1) : null,
                icon: const Icon(Icons.arrow_back),
                color: canRetreat ? kHeaderTextColor : disabledNavColor,
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: 'Next sector',
                onPressed:
                    canAdvance ? () => _goToSector(_sectorIndex + 1) : null,
                icon: const Icon(Icons.arrow_forward),
                color: canAdvance ? kHeaderTextColor : disabledNavColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MultiSectorTimelinePainter extends CustomPainter {
  MultiSectorTimelinePainter({
    required this.layout,
    required this.testProgress,
  });

  final SectorMapLayout layout;
  final Map<String, double> testProgress;

  Paint _strokePaintForSector(int sector) {
    return Paint()
      ..color = timelineColorForSector(sector)
      ..style = PaintingStyle.stroke
      ..strokeWidth = kLineWidth
      ..strokeCap = StrokeCap.round;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (var i = 0; i < layout.sectors.length; i++) {
      final sector = layout.sectors[i];
      if (sector.lessons.isEmpty) {
        continue;
      }

      final sectorColor = timelineColorForSector(sector.sector);
      final linePaint = _strokePaintForSector(sector.sector);
      final bubbleStrokePaint = Paint()
        ..color = sectorColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = kLineWidth;

      final hasNextSector = i < layout.sectors.length - 1;
      _drawSectorPath(
        canvas,
        sector,
        linePaint,
        shortenHorizontal: hasNextSector,
      );

      if (hasNextSector) {
        final nextSector = layout.sectors[i + 1];
        _drawInterSectorConnector(
          canvas,
          exit: Offset(sector.exitX, sector.exitY),
          entry: nextSector.entryBottom,
          cornerRadius: sector.cornerRadius,
          paint: _strokePaintForSector(nextSector.sector),
        );
      }

      for (final node in sector.lessonNodes) {
        canvas.drawCircle(node.center, kBubbleSize / 2, fillPaint);
        canvas.drawCircle(node.center, kBubbleSize / 2, bubbleStrokePaint);

        if (node.lesson.hasTest) {
          ProgressRingPainter.paintRing(
            canvas,
            node.center,
            testProgress[lessonScoreKey(sector.sector, node.lesson.lesson)],
          );
        }
      }
    }
  }

  void _drawSectorPath(
    Canvas canvas,
    SectorLayout sector,
    Paint paint, {
    required bool shortenHorizontal,
  }) {
    final lineX = sector.lineX;
    final topY = sector.origin.dy + sector.topY;
    final bottomY = sector.origin.dy + sector.bottomY;
    final rightX = sector.exitX;
    final cornerRadius = sector.cornerRadius;
    final horizontalEnd =
        shortenHorizontal ? rightX - cornerRadius : rightX;

    if (cornerRadius <= 0) {
      canvas.drawLine(Offset(lineX, topY), Offset(lineX, bottomY), paint);
      canvas.drawLine(Offset(lineX, topY), Offset(horizontalEnd, topY), paint);
      return;
    }

    canvas.drawLine(
      Offset(lineX + cornerRadius, topY),
      Offset(horizontalEnd, topY),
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

  void _drawInterSectorConnector(
    Canvas canvas, {
    required Offset exit,
    required Offset entry,
    required double cornerRadius,
    required Paint paint,
  }) {
    final radius = math.min(cornerRadius, kTimelineCornerRadius);
    if (radius <= 0) {
      canvas.drawLine(exit, entry, paint);
      return;
    }

    final exitX = exit.dx;
    final exitY = exit.dy;

    canvas.drawLine(
      Offset(exitX, exitY - radius),
      Offset(exitX, entry.dy),
      paint,
    );

    final arcRect = Rect.fromLTWH(
      exitX - radius * 2,
      exitY - radius * 2,
      radius * 2,
      radius * 2,
    );
    canvas.drawArc(
      arcRect,
      math.pi / 2,
      -math.pi / 2,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant MultiSectorTimelinePainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.testProgress != testProgress;
  }
}
