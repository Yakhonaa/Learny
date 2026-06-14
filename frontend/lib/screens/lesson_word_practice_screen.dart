import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/theme/app_colors.dart';
import 'package:learny/widgets/sector_timeline.dart';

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
    return GestureDetector(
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
    );
  }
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
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: kHeaderBackground,
        borderRadius: BorderRadius.circular(kHeaderBorderRadius),
        border: Border.all(
          color: kTimelineBlue.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: kHeaderTextColor.withValues(alpha: 0.65),
                ),
          ),
          const SizedBox(height: 8),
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
    );
  }
}
