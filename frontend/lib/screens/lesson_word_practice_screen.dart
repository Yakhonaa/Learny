import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/theme/app_colors.dart';
import 'package:learny/widgets/sector_timeline.dart';

const double _kCardHorizontalPadding = 20;
const double _kCardVerticalPadding = 24;
const double _kCardLabelGap = 8;
const double _kCardMinHeight = 120;
const double _kCardHeightSlack = 8;

class LessonWordPracticeScreen extends StatefulWidget {
  const LessonWordPracticeScreen({
    super.key,
    required this.lesson,
    required this.wordPairs,
  });

  final LessonEntry lesson;
  final List<WordPair> wordPairs;

  @override
  State<LessonWordPracticeScreen> createState() =>
      _LessonWordPracticeScreenState();
}

class _LessonWordPracticeScreenState extends State<LessonWordPracticeScreen> {
  late final List<WordPair> _shuffledPairs;

  @override
  void initState() {
    super.initState();
    _shuffledPairs = List<WordPair>.from(widget.wordPairs)..shuffle(math.Random());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: learnyAppBar(
        context,
        title: 'Practice Words',
        subtitle: widget.lesson.header,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _shuffledPairs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return _WordFlipCard(pair: _shuffledPairs[index]);
        },
      ),
    );
  }
}

class _WordFlipCard extends StatefulWidget {
  const _WordFlipCard({required this.pair});

  final WordPair pair;

  @override
  State<_WordFlipCard> createState() => _WordFlipCardState();
}

class _WordFlipCardState extends State<_WordFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;
  bool _showUkrainian = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _rotation = Tween<double>(begin: 0, end: math.pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _showUkrainian = true);
      } else if (status == AnimationStatus.dismissed) {
        setState(() => _showUkrainian = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_controller.isAnimating) {
      return;
    }

    if (_showUkrainian) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = _stableCardHeight(
          context,
          constraints.maxWidth,
          widget.pair,
        );

        return SizedBox(
          height: cardHeight,
          child: GestureDetector(
            onTap: _flip,
            behavior: HitTestBehavior.opaque,
            child: AnimatedBuilder(
              animation: _rotation,
              builder: (context, child) {
                final angle = _rotation.value;
                final showBack = angle >= math.pi / 2;

                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(angle),
                  child: showBack
                      ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..rotateY(math.pi),
                          child: _CardFace(
                            label: 'Ukrainian',
                            text: widget.pair.ukrainian,
                          ),
                        )
                      : _CardFace(
                          label: 'English',
                          text: widget.pair.english,
                        ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

double _stableCardHeight(BuildContext context, double maxWidth, WordPair pair) {
  final textScaler = MediaQuery.textScalerOf(context);
  final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
        color: kHeaderTextColor.withValues(alpha: 0.65),
      );
  final textStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
        color: kHeaderTextColor,
        fontWeight: FontWeight.w600,
      );
  final contentWidth = maxWidth - _kCardHorizontalPadding * 2;

  double measureFace(String label, String text) {
    final labelHeight =
        _textBlockHeight(label, labelStyle, contentWidth, textScaler);
    final textHeight =
        _textBlockHeight(text, textStyle, contentWidth, textScaler);
    return _kCardVerticalPadding * 2 +
        labelHeight +
        _kCardLabelGap +
        textHeight;
  }

  final measured = math.max(
    measureFace('English', pair.english),
    measureFace('Ukrainian', pair.ukrainian),
  );

  return math.max(_kCardMinHeight, measured.ceilToDouble()) + _kCardHeightSlack;
}

double _textBlockHeight(
  String text,
  TextStyle? style,
  double maxWidth,
  TextScaler textScaler,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: null,
  )..layout(maxWidth: maxWidth);

  return painter.height;
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.label,
    required this.text,
  });

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: _kCardHorizontalPadding,
        vertical: _kCardVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: kHeaderBackground,
        borderRadius: BorderRadius.circular(kHeaderBorderRadius),
        border: Border.all(
          color: kTimelineBlue.withValues(alpha: 0.2),
        ),
      ),
      child: Align(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: kHeaderTextColor.withValues(alpha: 0.65),
                  ),
            ),
            const SizedBox(height: _kCardLabelGap),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: kHeaderTextColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
