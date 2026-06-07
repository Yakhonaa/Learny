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
      solution: match.group(3)!.trim(),
    );
  }
}

class LessonEntry {
  const LessonEntry({
    required this.lesson,
    required this.header,
    required this.text,
    required this.test,
  });

  final int lesson;
  final String header;
  final String text;
  final List<String> test;

  bool get hasTest => test.isNotEmpty;

  List<TestQuestion> get testQuestions =>
      test.map(TestQuestion.parse).whereType<TestQuestion>().toList();

  factory LessonEntry.fromJson(Map<String, dynamic> json) {
    final rawText = json['Text'] as String? ?? '';
    final rawHeader = json['Header'] as String?;
    final rawTest = (json['Test'] as List<dynamic>? ?? [])
        .map((line) => line as String)
        .toList();

    if (rawHeader != null) {
      return LessonEntry(
        lesson: (json['Lesson'] as num).toInt(),
        header: rawHeader,
        text: rawText,
        test: rawTest,
      );
    }

    // Backward-compatible with responses that only include Text.
    final newlineIndex = rawText.indexOf('\n');
    if (newlineIndex < 0) {
      return LessonEntry(
        lesson: (json['Lesson'] as num).toInt(),
        header: rawText,
        text: '',
        test: rawTest,
      );
    }

    return LessonEntry(
      lesson: (json['Lesson'] as num).toInt(),
      header: rawText.substring(0, newlineIndex),
      text: rawText.substring(newlineIndex + 1),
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

class AllLessonsResponse {
  const AllLessonsResponse({required this.sectors});

  final List<SectorLessons> sectors;

  factory AllLessonsResponse.fromJson(Map<String, dynamic> json) {
    final sectorsJson = json['Sectors'] as List<dynamic>;
    return AllLessonsResponse(
      sectors: sectorsJson
          .map((sector) => SectorLessons.fromJson(sector as Map<String, dynamic>))
          .toList(),
    );
  }
}
