import 'package:flutter_test/flutter_test.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/models/test_result.dart';

void main() {
  test('TestQuestion.parse splits index, problem, and solution', () {
    final question = TestQuestion.parse('1.Behind-позаду');

    expect(question, isNotNull);
    expect(question!.index, 1);
    expect(question.problem, 'Behind');
    expect(question.solution, 'позаду');
  });

  test('LessonEntry.fromJson reads Test array', () {
    final lesson = LessonEntry.fromJson({
      'Lesson': 2,
      'Header': 'Header',
      'Text': 'Body',
      'Test': ['1.Behind-позаду', '2.Around-навколо'],
    });

    expect(lesson.hasTest, isTrue);
    expect(lesson.testQuestions, hasLength(2));
  });

  test('compareAnswerCharacterByCharacter requires exact character match', () {
    expect(compareAnswerCharacterByCharacter('позаду', 'позаду'), isTrue);
    expect(compareAnswerCharacterByCharacter('позаду ', 'позаду'), isTrue);
    expect(compareAnswerCharacterByCharacter('позадi', 'позаду'), isFalse);
    expect(compareAnswerCharacterByCharacter('позад', 'позаду'), isFalse);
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
