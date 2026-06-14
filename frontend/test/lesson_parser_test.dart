import 'package:flutter_test/flutter_test.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/services/lesson_parser.dart';

void main() {
  test('LessonParser.parseAllLessons groups sectors and parses rule/test blocks', () {
    final response = LessonParser.parseAllLessons({
      '1-1.txt': 'Lesson one header\n#R\nBody one',
      '1-2.txt': '''
Lesson two header
#W
Body two
#RULE
1.Behind - позаду
2.Around - навколо
#RULE
#TEST
1.Behind-позаду
2.Around-навколо
''',
      '1-4.txt': 'Lesson four header\n#C\nBody four',
      '2-2.txt': 'Sector two header\n#R\nBody two',
    });

    expect(response.sectors, hasLength(2));

    final sectorOne = response.sectors[0];
    expect(sectorOne.sector, 1);
    expect(sectorOne.lessonCount, 4);
    expect(sectorOne.lessons, hasLength(3));
    expect(sectorOne.lessons[0].header, 'Lesson one header');
    expect(sectorOne.lessons[0].type, 'Reading');
    expect(sectorOne.lessons[1].type, 'Words');
    expect(sectorOne.lessons[1].rule, '1.Behind - позаду\n2.Around - навколо');
    expect(sectorOne.lessons[1].test, ['1.Behind-позаду', '2.Around-навколо']);

    final sectorTwo = response.sectors[1];
    expect(sectorTwo.sector, 2);
    expect(sectorTwo.lessonCount, 2);
    expect(sectorTwo.lessons.single.header, 'Sector two header');
  });

  test('LessonParser.parseLessonFile maps type markers', () {
    final lesson = LessonParser.parseLessonFile(1, 'Title\n#W\nBody');

    expect(lesson.header, 'Title');
    expect(lesson.type, 'Words');
    expect(lesson.text, 'Body');
  });

  test('LessonParser.parseLessonFile extracts #RE practice and keeps content in rule', () {
    final lesson = LessonParser.parseLessonFile(3, '''
Continious actions
#C
#RULE
Rule intro
#RE
1. I will be reading - Я буду читати
2. They were walking - Вони ходили
#RE
#RULE

#TEST
1. I will be reading - Я буду читати
''');

    expect(lesson.type, 'Concept');
    expect(lesson.rule, contains('Rule intro'));
    expect(lesson.rule, contains('1. I will be reading - Я буду читати'));
    expect(lesson.rule, contains('2. They were walking - Вони ходили'));
    expect(lesson.rule, isNot(contains('#RE')));
    expect(lesson.practice, [
      '1. I will be reading - Я буду читати',
      '2. They were walking - Вони ходили',
    ]);
    expect(lesson.wordPairs, hasLength(2));
    expect(lesson.test, ['1. I will be reading - Я буду читати']);
  });
}
