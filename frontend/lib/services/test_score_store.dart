import 'package:shared_preferences/shared_preferences.dart';

import 'package:learny/models/lesson.dart';

class TestScoreStore {
  static String _key(int sector, int lesson) => 'test_score_$sector-$lesson';

  static Future<void> saveScore({
    required int sector,
    required int lesson,
    required int correctCount,
    required int totalCount,
  }) async {
    if (totalCount == 0) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(sector, lesson),
      '$correctCount/$totalCount',
    );
  }

  static Future<double?> getProgress(int sector, int lesson) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key(sector, lesson));
    if (value == null) {
      return null;
    }

    final parts = value.split('/');
    if (parts.length != 2) {
      return null;
    }

    final correct = int.tryParse(parts[0]);
    final total = int.tryParse(parts[1]);
    if (correct == null || total == null || total == 0) {
      return null;
    }

    return correct / total;
  }

  static Future<Map<String, double>> loadAllProgress(
    Iterable<({int sector, int lesson})> lessons,
  ) async {
    final progress = <String, double>{};
    for (final entry in lessons) {
      final value = await getProgress(entry.sector, entry.lesson);
      if (value != null) {
        progress['${entry.sector}-${entry.lesson}'] = value;
      }
    }
    return progress;
  }
}

String lessonScoreKey(int sector, int lesson) => '$sector-$lesson';

/// Earned points vs max possible across all tests in [lessons] for [sector].
double computeSectorCompletionPercent(
  int sector,
  List<LessonEntry> lessons,
  Map<String, double> progress,
) {
  var earned = 0.0;
  var maxScore = 0;

  for (final lesson in lessons) {
    if (!lesson.hasTest) {
      continue;
    }

    final questionCount = lesson.testQuestions.length;
    if (questionCount == 0) {
      continue;
    }

    maxScore += questionCount;
    final ratio = progress[lessonScoreKey(sector, lesson.lesson)];
    if (ratio != null) {
      earned += ratio * questionCount;
    }
  }

  if (maxScore == 0) {
    return 0;
  }

  return earned / maxScore * 100;
}
