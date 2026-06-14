class WordPair {
  const WordPair({
    required this.english,
    required this.ukrainian,
  });

  final String english;
  final String ukrainian;
}

final RegExp _wordPairLinePattern = RegExp(r'^(\d+)\.\s*(.+?)\s*-\s*(.+)$');

List<WordPair> parseWordPairs(List<String> practiceLines) {
  final pairs = <WordPair>[];
  final seenEnglish = <String>{};

  for (final line in practiceLines) {
    final match = _wordPairLinePattern.firstMatch(line.trim());
    if (match == null) {
      continue;
    }

    final english = match.group(2)!.trim();
    if (!seenEnglish.add(english.toLowerCase())) {
      continue;
    }

    pairs.add(
      WordPair(
        english: english,
        ukrainian: match.group(3)!.trim(),
      ),
    );
  }

  return pairs;
}

class TestQuestion {
  const TestQuestion({
    required this.index,
    required this.problem,
    required this.solution,
  });

  final int index;
  final String problem;
  final String solution;

  static TestQuestion? parse(String line) {
    final trimmed = line.trim();
    final match = RegExp(r'^(\d+)\.(.+)-(.+)$').firstMatch(trimmed);
    if (match == null) {
      return null;
    }

    return TestQuestion(
      index: int.parse(match.group(1)!),
      problem: match.group(2)!.trim(),
      solution: match.group(3)!.trim().toLowerCase(),
    );
  }
}

class LessonEntry {
  const LessonEntry({
    required this.lesson,
    required this.header,
    required this.type,
    required this.text,
    required this.rule,
    required this.practice,
    required this.test,
  });

  final int lesson;
  final String header;
  final String type;
  final String text;
  final String rule;
  final List<String> practice;
  final List<String> test;

  bool get hasRule => rule.isNotEmpty;

  bool get hasPractice => practice.isNotEmpty;

  bool get hasTest => test.isNotEmpty;

  List<TestQuestion> get testQuestions =>
      test.map(TestQuestion.parse).whereType<TestQuestion>().toList();

  List<WordPair> get wordPairs => parseWordPairs(practice);

  factory LessonEntry.fromJson(Map<String, dynamic> json) {
    final rawText = json['Text'] as String? ?? '';
    final rawHeader = json['Header'] as String?;
    final rawTest = (json['Test'] as List<dynamic>? ?? [])
        .map((line) => line as String)
        .toList();

    final rawType = json['Type'] as String? ?? '';
    final rawRule = json['Rule'] as String? ?? '';
    final rawPractice = (json['Practice'] as List<dynamic>? ?? [])
        .map((line) => line as String)
        .toList();

    if (rawHeader != null) {
      return LessonEntry(
        lesson: (json['Lesson'] as num).toInt(),
        header: rawHeader,
        type: rawType,
        text: rawText,
        rule: rawRule,
        practice: rawPractice,
        test: rawTest,
      );
    }

    // Backward-compatible with responses that only include Text.
    final newlineIndex = rawText.indexOf('\n');
    if (newlineIndex < 0) {
      return LessonEntry(
        lesson: (json['Lesson'] as num).toInt(),
        header: rawText,
        type: rawType,
        text: '',
        rule: rawRule,
        practice: rawPractice,
        test: rawTest,
      );
    }

    return LessonEntry(
      lesson: (json['Lesson'] as num).toInt(),
      header: rawText.substring(0, newlineIndex),
      type: rawType,
      text: rawText.substring(newlineIndex + 1),
      rule: rawRule,
      practice: rawPractice,
      test: rawTest,
    );
  }
}

class SectorLessons {
  const SectorLessons({
    required this.sector,
    required this.lessonCount,
    required this.lessons,
  });

  final int sector;
  final int lessonCount;
  final List<LessonEntry> lessons;

  factory SectorLessons.fromJson(Map<String, dynamic> json) {
    final lessonsJson = json['Lessons'] as List<dynamic>;
    return SectorLessons(
      sector: (json['Sector'] as num).toInt(),
      lessonCount: (json['LessonCount'] as num).toInt(),
      lessons: lessonsJson
          .map((lesson) => LessonEntry.fromJson(lesson as Map<String, dynamic>))
          .toList(),
    );
  }
}

class KnowledgeBaseLesson {
  const KnowledgeBaseLesson({
    required this.sector,
    required this.lesson,
  });

  final int sector;
  final LessonEntry lesson;
}

class AllLessonsResponse {
  const AllLessonsResponse({required this.sectors});

  final List<SectorLessons> sectors;

  List<KnowledgeBaseLesson> knowledgeBaseLessonsForType(String type) {
    final entries = <KnowledgeBaseLesson>[];
    for (final sector in sectors) {
      for (final lesson in sector.lessons) {
        if (lesson.type == type && lesson.hasRule) {
          entries.add(KnowledgeBaseLesson(sector: sector.sector, lesson: lesson));
        }
      }
    }

    entries.sort((a, b) {
      final sectorCompare = b.sector.compareTo(a.sector);
      if (sectorCompare != 0) {
        return sectorCompare;
      }
      return b.lesson.lesson.compareTo(a.lesson.lesson);
    });

    return entries;
  }

  factory AllLessonsResponse.fromJson(Map<String, dynamic> json) {
    final sectorsJson = json['Sectors'] as List<dynamic>;
    return AllLessonsResponse(
      sectors: sectorsJson
          .map((sector) => SectorLessons.fromJson(sector as Map<String, dynamic>))
          .toList(),
    );
  }
}
