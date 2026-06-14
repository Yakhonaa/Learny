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

    final existingProgress = await getProgress(sector, lesson);
    if (existingProgress != null && existingProgress >= 1.0) {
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

  /// Marks the first [count] lessons in global order as fully completed.
  ///
  /// Order is sector ascending, then lesson number ascending within each sector.
  /// Lessons without tests count toward [count] but do not create stored scores.
  /// Returns how many lessons were included (may be less than [count] if fewer exist).
  static Future<int> markFirstNLessonsComplete({
    required AllLessonsResponse lessons,
    required int count,
  }) async {
    if (count <= 0) {
      return 0;
    }

    var included = 0;
    for (final entry in lessonsInOrderFromBeginning(lessons)) {
      if (included >= count) {
        break;
      }

      final lesson = entry.lesson;
      if (lesson.hasTest) {
        final questionCount = lesson.testQuestions.length;
        if (questionCount > 0) {
          await saveScore(
            sector: entry.sector,
            lesson: lesson.lesson,
            correctCount: questionCount,
            totalCount: questionCount,
          );
        }
      }

      included++;
    }

    return included;
  }
}

String lessonScoreKey(int sector, int lesson) => '$sector-$lesson';

Iterable<({int sector, LessonEntry lesson})> lessonsInOrderFromBeginning(
  AllLessonsResponse lessons,
) sync* {
  for (final sector in lessons.sectors) {
    for (final lesson in sector.lessons) {
      yield (sector: sector.sector, lesson: lesson);
    }
  }
}

bool isLessonFullyScored(
  int sector,
  LessonEntry lesson,
  Map<String, double> progress,
) {
  if (!lesson.hasTest) {
    return false;
  }

  final ratio = progress[lessonScoreKey(sector, lesson.lesson)];
  return ratio != null && ratio >= 1.0;
}

bool isLessonCompleteForUnlock(
  int sector,
  LessonEntry lesson,
  Map<String, double> progress,
) {
  if (!lesson.hasTest) {
    return true;
  }

  return isLessonFullyScored(sector, lesson, progress);
}

bool isLessonUnlocked(
  SectorLessons sector,
  int lessonIndex,
  Map<String, double> progress,
) {
  if (lessonIndex <= 0) {
    return true;
  }

  for (var i = 0; i < lessonIndex; i++) {
    if (!isLessonCompleteForUnlock(
      sector.sector,
      sector.lessons[i],
      progress,
    )) {
      return false;
    }
  }

  return true;
}

bool isSectorFullyComplete(
  int sector,
  List<LessonEntry> lessons,
  Map<String, double> progress,
) {
  return computeSectorCompletionPercent(sector, lessons, progress) >= 100;
}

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

/// Earned correct answers vs max possible across every test in [sectors].
({double earned, int maxScore}) computeTotalScore(
  List<SectorLessons> sectors,
  Map<String, double> progress,
) {
  var earned = 0.0;
  var maxScore = 0;

  for (final sector in sectors) {
    for (final lesson in sector.lessons) {
      if (!lesson.hasTest) {
        continue;
      }

      final questionCount = lesson.testQuestions.length;
      if (questionCount == 0) {
        continue;
      }

      maxScore += questionCount;
      final ratio = progress[lessonScoreKey(sector.sector, lesson.lesson)];
      if (ratio != null) {
        earned += ratio * questionCount;
      }
    }
  }

  return (earned: earned, maxScore: maxScore);
}

