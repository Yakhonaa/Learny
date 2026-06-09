import 'package:flutter/material.dart';
import 'package:learny/config/api_config.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/services/lesson_api.dart';
import 'package:learny/services/test_score_store.dart';
import 'package:learny/theme/app_colors.dart';
import 'package:learny/widgets/progress_ring.dart';
const double _kProfileHorizontalPadding = 16;
const double _kScoreBarHeight = 10;
const double _kScoreSectionRadius = 12;
const Color _kScoreSectionBackground = Color.fromRGBO(236, 240, 244, 1);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.isActive = false,
  });

  final bool isActive;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AllLessonsResponse? _lessons;
  Map<String, double> _testProgress = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final lessons =
          await LessonApi(baseUrl: ApiConfig.baseUrl).fetchAllLessons();
      final progress = await TestScoreStore.loadAllProgress(
        lessons.sectors.expand(
          (sector) => sector.lessons.map(
            (lesson) => (sector: sector.sector, lesson: lesson.lesson),
          ),
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _lessons = lessons;
        _testProgress = progress;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Failed to load profile.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final lessons = _lessons;
    if (lessons == null) {
      return const SizedBox.shrink();
    }

    final totalScore = computeTotalScore(lessons.sectors, _testProgress);
    final progressValue = totalScore.maxScore == 0
        ? 0.0
        : totalScore.earned / totalScore.maxScore;

    return Padding(
      padding: const EdgeInsets.all(_kProfileHorizontalPadding),
      child: Align(
        alignment: Alignment.topCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _kScoreSectionBackground,
            borderRadius: BorderRadius.circular(_kScoreSectionRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total score',
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: kHeaderTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                    ),
                    Text(
                      '${totalScore.earned.round()} / ${totalScore.maxScore}',
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: kHeaderTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(_kScoreBarHeight / 2),
                  child: SizedBox(
                    height: _kScoreBarHeight,
                    child: LinearProgressIndicator(
                      value: progressValue,
                      minHeight: _kScoreBarHeight,
                      backgroundColor: Color.fromRGBO(0, 170, 0, 0.15),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        kProgressRingGreen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
