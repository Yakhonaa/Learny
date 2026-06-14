import 'package:learny/models/lesson.dart';

final RegExp _filenamePattern = RegExp(r'^(\d+)-(\d+)\.txt$');
final RegExp _typeMarkerPattern = RegExp(r'^#\s*([WRC])$', caseSensitive: false);
final RegExp _ruleMarkerPattern = RegExp(r'^#RULE\s*$', multiLine: true, caseSensitive: false);
final RegExp _reMarkerPattern = RegExp(r'^#RE\s*$', multiLine: true, caseSensitive: false);
final RegExp _testMarkerPattern = RegExp(r'^#TEST\s*$', multiLine: true, caseSensitive: false);

class LessonParser {
  const LessonParser._();

  static AllLessonsResponse parseAllLessons(Map<String, String> filesByFilename) {
    final lessonsBySector = <int, List<LessonEntry>>{};
    final maxLessonBySector = <int, int>{};

    for (final entry in filesByFilename.entries) {
      final match = _filenamePattern.firstMatch(entry.key);
      if (match == null) {
        continue;
      }

      final sector = int.parse(match.group(1)!);
      final lessonNumber = int.parse(match.group(2)!);
      final parsed = parseLessonFile(lessonNumber, entry.value);

      lessonsBySector.putIfAbsent(sector, () => []).add(parsed);
      final currentMax = maxLessonBySector[sector] ?? 0;
      if (lessonNumber > currentMax) {
        maxLessonBySector[sector] = lessonNumber;
      }
    }

    final sectors = lessonsBySector.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return AllLessonsResponse(
      sectors: [
        for (final entry in sectors)
          SectorLessons(
            sector: entry.key,
            lessonCount: maxLessonBySector[entry.key] ?? 0,
            lessons: entry.value..sort((a, b) => a.lesson.compareTo(b.lesson)),
          ),
      ],
    );
  }

  static LessonEntry parseLessonFile(int lesson, String content) {
    final normalized = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final firstNewlineIndex = normalized.indexOf('\n');

    if (firstNewlineIndex < 0) {
      return LessonEntry(
        lesson: lesson,
        header: normalized,
        type: '',
        text: '',
        rule: '',
        practice: const [],
        test: const [],
      );
    }

    final header = normalized.substring(0, firstNewlineIndex);
    final afterHeader = normalized.substring(firstNewlineIndex + 1);
    var type = '';
    var remainder = afterHeader;

    final secondNewlineIndex = afterHeader.indexOf('\n');
    if (secondNewlineIndex < 0) {
      final mappedType = _mapTypeMarker(afterHeader.trim());
      if (mappedType.isNotEmpty) {
        type = mappedType;
        remainder = '';
      }
    } else {
      final typeLine = afterHeader.substring(0, secondNewlineIndex).trim();
      final mappedType = _mapTypeMarker(typeLine);
      if (mappedType.isNotEmpty) {
        type = mappedType;
        remainder = afterHeader.substring(secondNewlineIndex + 1);
      }
    }

    final sections = _parseBody(remainder);
    return LessonEntry(
      lesson: lesson,
      header: header,
      type: type,
      text: sections.text,
      rule: sections.rule,
      practice: sections.practice,
      test: sections.test,
    );
  }

  static _BodySections _parseBody(String remainder) {
    final practiceExtraction = _extractPracticeMarkers(remainder);
    var working = practiceExtraction.working;
    final practice = practiceExtraction.practice;

    var rule = '';
    final ruleSection = _extractDelimitedSection(working, _ruleMarkerPattern);
    if (ruleSection != null) {
      rule = ruleSection.content;
      working = ruleSection.remainder;
    }

    final testMatch = _testMarkerPattern.firstMatch(working);
    if (testMatch == null) {
      return _BodySections(
        text: working.trimRight(),
        rule: rule,
        practice: practice,
        test: const [],
      );
    }

    final text = working.substring(0, testMatch.start).trimRight();
    final testSection = working.substring(testMatch.end).trimLeft();
    final testLines = _linesFromSection(testSection);

    return _BodySections(
      text: text,
      rule: rule,
      practice: practice,
      test: testLines,
    );
  }

  /// Strips `#RE` marker lines but keeps their inner content in place so it can
  /// flow into the surrounding `#RULE` text shown on the lesson page.
  static ({List<String> practice, String working}) _extractPracticeMarkers(
    String working,
  ) {
    final matches = _reMarkerPattern.allMatches(working).toList();
    if (matches.length < 2) {
      return (practice: const <String>[], working: working);
    }

    final blockStart = matches[0].start;
    final contentStart = matches[0].end;
    final contentEnd = matches[1].start;
    final blockEnd = matches[1].end;
    final content = working.substring(contentStart, contentEnd).trim();
    final practice = _linesFromSection(content);
    final innerContent = content.isEmpty ? '' : '\n$content\n';
    final updatedWorking =
        working.substring(0, blockStart) + innerContent + working.substring(blockEnd);

    return (practice: practice, working: updatedWorking);
  }

  static ({String content, String remainder})? _extractDelimitedSection(
    String working,
    RegExp markerPattern,
  ) {
    final matches = markerPattern.allMatches(working).toList();
    if (matches.length < 2) {
      return null;
    }

    final blockStart = matches[0].start;
    final contentStart = matches[0].end;
    final contentEnd = matches[1].start;
    final blockEnd = matches[1].end;
    final content = working.substring(contentStart, contentEnd).trim();
    final remainder =
        (working.substring(0, blockStart) + working.substring(blockEnd)).trim();

    return (content: content, remainder: remainder);
  }

  static List<String> _linesFromSection(String content) {
    return content
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  static String _mapTypeMarker(String typeLine) {
    final match = _typeMarkerPattern.firstMatch(typeLine);
    if (match == null) {
      return '';
    }

    return switch (match.group(1)!.toUpperCase()) {
      'W' => 'Words',
      'R' => 'Reading',
      'C' => 'Concept',
      _ => '',
    };
  }
}

class _BodySections {
  const _BodySections({
    required this.text,
    required this.rule,
    required this.practice,
    required this.test,
  });

  final String text;
  final String rule;
  final List<String> practice;
  final List<String> test;
}
