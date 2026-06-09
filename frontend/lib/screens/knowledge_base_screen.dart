import 'package:flutter/material.dart';
import 'package:learny/config/api_config.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/screens/knowledge_base_type_screen.dart';
import 'package:learny/services/lesson_api.dart';
import 'package:learny/services/test_score_store.dart';
import 'package:learny/theme/app_colors.dart';

const double kKnowledgeBaseSideMargin = 16;
const double kKnowledgeBaseGridGap = 12;
const double kKnowledgeBaseButtonRadius = 12;
const Color kKnowledgeBaseButtonBackground = Color(0xFFE3F2FD);

class _KnowledgeBaseItem {
  const _KnowledgeBaseItem({
    required this.icon,
    required this.label,
    this.lessonType,
  });

  final IconData icon;
  final String label;
  final String? lessonType;
}

class KnowledgeBaseScreen extends StatefulWidget {
  const KnowledgeBaseScreen({super.key});

  @override
  State<KnowledgeBaseScreen> createState() => _KnowledgeBaseScreenState();
}

class _KnowledgeBaseScreenState extends State<KnowledgeBaseScreen> {
  AllLessonsResponse? _lessons;
  Map<String, double> _testProgress = {};
  bool _loading = true;
  String? _error;

  static const _items = [
    _KnowledgeBaseItem(icon: Icons.abc, label: 'Words', lessonType: 'Words'),
    _KnowledgeBaseItem(
      icon: Icons.menu_book_outlined,
      label: 'Reading',
      lessonType: 'Reading',
    ),
    _KnowledgeBaseItem(
      icon: Icons.lightbulb_outline,
      label: 'Concept',
      lessonType: 'Concept',
    ),
    _KnowledgeBaseItem(icon: Icons.quiz_outlined, label: 'Practice'),
  ];

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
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

  Future<void> _refreshProgress() async {
    final lessons = _lessons;
    if (lessons == null) {
      return;
    }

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

    setState(() => _testProgress = progress);
  }

  Future<void> _openTypePage(_KnowledgeBaseItem item) async {
    final lessonType = item.lessonType;
    if (lessonType == null || _lessons == null) {
      return;
    }

    await _refreshProgress();

    final entries = _lessons!
        .knowledgeBaseLessonsForType(lessonType)
        .where(
          (entry) => isLessonFullyScored(
            entry.sector,
            entry.lesson,
            _testProgress,
          ),
        )
        .toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KnowledgeBaseTypeScreen(
          title: item.label,
          entries: entries,
        ),
      ),
    );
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
                'Failed to load knowledge base.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _loadLessons,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonSize =
            (constraints.maxWidth - kKnowledgeBaseSideMargin * 2 - kKnowledgeBaseGridGap) /
                2;

        return Padding(
          padding: const EdgeInsets.all(kKnowledgeBaseSideMargin),
          child: Column(
            children: [
              Row(
                children: [
                  _KnowledgeBaseButton(
                    item: _items[0],
                    size: buttonSize,
                    onTap: () => _openTypePage(_items[0]),
                  ),
                  const SizedBox(width: kKnowledgeBaseGridGap),
                  _KnowledgeBaseButton(
                    item: _items[1],
                    size: buttonSize,
                    onTap: () => _openTypePage(_items[1]),
                  ),
                ],
              ),
              const SizedBox(height: kKnowledgeBaseGridGap),
              Row(
                children: [
                  _KnowledgeBaseButton(
                    item: _items[2],
                    size: buttonSize,
                    onTap: () => _openTypePage(_items[2]),
                  ),
                  const SizedBox(width: kKnowledgeBaseGridGap),
                  _KnowledgeBaseButton(
                    item: _items[3],
                    size: buttonSize,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KnowledgeBaseButton extends StatelessWidget {
  const _KnowledgeBaseButton({
    required this.item,
    required this.size,
    this.onTap,
  });

  final _KnowledgeBaseItem item;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: kKnowledgeBaseButtonBackground,
            borderRadius: BorderRadius.circular(kKnowledgeBaseButtonRadius),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: size * 0.35,
                color: kTimelineBlue,
              ),
              const SizedBox(height: 8),
              Text(
                item.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: kHeaderTextColor,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
