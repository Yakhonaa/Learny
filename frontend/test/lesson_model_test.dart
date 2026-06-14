import 'package:flutter_test/flutter_test.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/models/test_result.dart';
import 'package:learny/services/test_score_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('TestQuestion.parse splits index, problem, and solution', () {
    final question = TestQuestion.parse('1.Behind-позаду');

    expect(question, isNotNull);
    expect(question!.index, 1);
    expect(question.problem, 'Behind');
    expect(question.solution, 'позаду');
  });

  test('parseWordPairs reads english-ukrainian lines from #RE practice block', () {
    const lesson = LessonEntry(
      lesson: 1,
      header: 'Identities',
      type: 'Words',
      text: 'Intro',
      rule: '1. You - ти\n2. Your - твоє',
      practice: ['1. You - ти', '2. Your - твоє', '3. They - вони'],
      test: ['1. You - ти', '2. Your - твоє', '3. They - вони'],
    );

    expect(lesson.hasPractice, isTrue);
    expect(lesson.wordPairs, hasLength(3));
    expect(lesson.wordPairs.first.english, 'You');
    expect(lesson.wordPairs.first.ukrainian, 'ти');
    expect(lesson.wordPairs.last.english, 'They');
  });

  test('isLessonFullyScored requires a perfect test score', () {
    const lesson = LessonEntry(
      lesson: 2,
      header: 'Words lesson',
      type: 'Words',
      text: 'Intro',
      rule: '1. Behind - позаду',
      practice: const [],
      test: ['1.Behind-позаду'],
    );

    expect(
      isLessonFullyScored(1, lesson, {'1-2': 1.0}),
      isTrue,
    );
    expect(
      isLessonFullyScored(1, lesson, {'1-2': 0.5}),
      isFalse,
    );
    expect(isLessonFullyScored(1, lesson, {}), isFalse);
  });

  test('isLessonUnlocked requires previous lessons to be complete', () {
    const sector = SectorLessons(
      sector: 1,
      lessonCount: 2,
      lessons: [
        LessonEntry(
          lesson: 1,
          header: 'First',
          type: 'Reading',
          text: '',
          rule: '',
          practice: const [],
          test: ['1.A-a'],
        ),
        LessonEntry(
          lesson: 2,
          header: 'Second',
          type: 'Words',
          text: '',
          rule: 'Rule',
          practice: const [],
          test: ['1.B-b'],
        ),
      ],
    );

    expect(isLessonUnlocked(sector, 0, {}), isTrue);
    expect(isLessonUnlocked(sector, 1, {}), isFalse);
    expect(isLessonUnlocked(sector, 1, {'1-1': 1.0}), isTrue);
  });

  test('AllLessonsResponse filters knowledge base lessons by type with rules', () {
    final response = AllLessonsResponse.fromJson({
      'Sectors': [
        {
          'Sector': 1,
          'LessonCount': 2,
          'Lessons': [
            {
              'Lesson': 1,
              'Header': 'Words lesson',
              'Type': 'Words',
              'Text': 'Intro',
              'Rule': '1. Behind - позаду',
              'Test': [],
            },
            {
              'Lesson': 2,
              'Header': 'Reading lesson',
              'Type': 'Reading',
              'Text': 'Intro',
              'Rule': '',
              'Test': [],
            },
          ],
        },
      ],
    });

    final words = response.knowledgeBaseLessonsForType('Words');
    expect(words, hasLength(1));
    expect(words.first.lesson.header, 'Words lesson');
    expect(words.first.lesson.rule, '1. Behind - позаду');
    expect(response.knowledgeBaseLessonsForType('Reading'), isEmpty);
  });

  test('LessonEntry.fromJson reads Test array', () {
    final lesson = LessonEntry.fromJson({
      'Lesson': 2,
      'Header': 'Header',
      'Type': 'Words',
      'Text': 'Body',
      'Rule': '1.Behind - позаду',
      'Test': ['1.Behind-позаду', '2.Around-навколо'],
    });

    expect(lesson.type, 'Words');
    expect(lesson.rule, '1.Behind - позаду');
    expect(lesson.hasRule, isTrue);
    expect(lesson.hasTest, isTrue);
    expect(lesson.testQuestions, hasLength(2));
  });

  test('compareAnswerCharacterByCharacter ignores case and surrounding spaces', () {
    expect(compareAnswerCharacterByCharacter('позаду', 'позаду'), isTrue);
    expect(compareAnswerCharacterByCharacter('позаду ', 'позаду'), isTrue);
    expect(compareAnswerCharacterByCharacter('ПОЗАДУ', 'позаду'), isTrue);
    expect(compareAnswerCharacterByCharacter('позадi', 'позаду'), isFalse);
    expect(compareAnswerCharacterByCharacter('позад', 'позаду'), isFalse);
  });

  test('saveScore keeps an existing perfect score on retake', () async {
    SharedPreferences.setMockInitialValues({
      'test_score_1-1': '3/3',
    });

    await TestScoreStore.saveScore(
      sector: 1,
      lesson: 1,
      correctCount: 1,
      totalCount: 3,
    );

    expect(await TestScoreStore.getProgress(1, 1), 1.0);
  });

  test('saveScore updates a score that is below 100 percent', () async {
    SharedPreferences.setMockInitialValues({
      'test_score_1-1': '2/3',
    });

    await TestScoreStore.saveScore(
      sector: 1,
      lesson: 1,
      correctCount: 3,
      totalCount: 3,
    );

    expect(await TestScoreStore.getProgress(1, 1), 1.0);
  });

  test('computeTotalScore sums earned answers across all sectors', () {
    const sectors = [
      SectorLessons(
        sector: 1,
        lessonCount: 2,
        lessons: [
          LessonEntry(
            lesson: 1,
            header: 'First',
            type: 'Words',
            text: '',
            rule: '',
            practice: const [],
            test: ['1.A-a', '2.B-b'],
          ),
          LessonEntry(
            lesson: 2,
            header: 'Second',
            type: 'Reading',
            text: '',
            rule: '',
            practice: const [],
            test: [],
          ),
        ],
      ),
      SectorLessons(
        sector: 2,
        lessonCount: 1,
        lessons: [
          LessonEntry(
            lesson: 1,
            header: 'Third',
            type: 'Concept',
            text: '',
            rule: '',
            practice: const [],
            test: ['1.C-c'],
          ),
        ],
      ),
    ];

    final total = computeTotalScore(sectors, {'1-1': 1.0, '2-1': 0.5});

    expect(total.maxScore, 3);
    expect(total.earned, 2.5);
  });

  test('markFirstNLessonsComplete saves perfect scores from the beginning', () async {
    SharedPreferences.setMockInitialValues({});

    const lessons = AllLessonsResponse(
      sectors: [
        SectorLessons(
          sector: 1,
          lessonCount: 2,
          lessons: [
            LessonEntry(
              lesson: 1,
              header: 'First',
              type: 'Words',
              text: '',
              rule: '',
              practice: const [],
              test: ['1.A-a', '2.B-b'],
            ),
            LessonEntry(
              lesson: 2,
              header: 'Second',
              type: 'Reading',
              text: '',
              rule: '',
              practice: const [],
              test: ['1.C-c'],
            ),
          ],
        ),
        SectorLessons(
          sector: 2,
          lessonCount: 1,
          lessons: [
            LessonEntry(
              lesson: 1,
              header: 'Third',
              type: 'Concept',
              text: '',
              rule: '',
              practice: const [],
              test: ['1.D-d'],
            ),
          ],
        ),
      ],
    );

    final marked = await TestScoreStore.markFirstNLessonsComplete(
      lessons: lessons,
      count: 2,
    );

    expect(marked, 2);
    expect(await TestScoreStore.getProgress(1, 1), 1.0);
    expect(await TestScoreStore.getProgress(1, 2), 1.0);
    expect(await TestScoreStore.getProgress(2, 1), isNull);
  });

  test('gradeTestAnswers counts correct answers', () {
    final questions = [
      TestQuestion(index: 1, problem: 'Behind', solution: 'позаду'),
      TestQuestion(index: 2, problem: 'Around', solution: 'навколо'),
    ];

    final results = gradeTestAnswers(questions, ['позаду', 'wrong']);

    expect(results[0].isCorrect, isTrue);
    expect(results[1].isCorrect, isFalse);
  });
}
