import 'package:flutter/material.dart';
import 'package:learny/config/api_config.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/services/lesson_api.dart';
import 'package:learny/services/test_score_store.dart';
import 'package:learny/widgets/sector_timeline.dart';

void main() {
  runApp(const LearnyApp());
}

class LearnyApp extends StatelessWidget {
  const LearnyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learny',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LessonScreen(),
    );
  }
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  AllLessonsResponse? _lessons;
  Map<String, double> _testProgress = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Iterable<({int sector, int lesson})> _lessonKeys(AllLessonsResponse data) {
    return data.sectors.expand(
      (sector) => sector.lessons.map(
        (lesson) => (sector: sector.sector, lesson: lesson.lesson),
      ),
    );
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final lessons = await LessonApi(baseUrl: ApiConfig.baseUrl).fetchAllLessons();
      final progress = await TestScoreStore.loadAllProgress(_lessonKeys(lessons));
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

    final progress = await TestScoreStore.loadAllProgress(_lessonKeys(lessons));
    if (!mounted) {
      return;
    }
    setState(() => _testProgress = progress);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Failed to load lessons.\n$_error',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
      );
    }

    if (_lessons!.sectors.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('No lessons found.')),
      );
    }

    final sector = _lessons!.sectors.firstWhere(
      (entry) => entry.sector == 1,
      orElse: () => _lessons!.sectors.first,
    );

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SectorTimeline(
            sector: sector.sector,
            lessons: sector.lessons,
            height: constraints.maxHeight,
            testProgress: _testProgress,
            onLessonOpened: _refreshProgress,
          );
        },
      ),
    );
  }
}
