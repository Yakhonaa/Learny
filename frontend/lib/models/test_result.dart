import 'package:learny/models/lesson.dart';

class TestAnswerResult {
  const TestAnswerResult({
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
  });

  final TestQuestion question;
  final String userAnswer;
  final bool isCorrect;
}

bool compareAnswerCharacterByCharacter(String userAnswer, String expected) {
  final user = userAnswer.trim();
  final solution = expected.trim();

  if (user.length != solution.length) {
    return false;
  }

  for (var i = 0; i < user.length; i++) {
    if (user[i] != solution[i]) {
      return false;
    }
  }

  return true;
}

List<TestAnswerResult> gradeTestAnswers(
  List<TestQuestion> questions,
  List<String> userAnswers,
) {
  return List.generate(questions.length, (index) {
    final userAnswer = userAnswers[index];
    return TestAnswerResult(
      question: questions[index],
      userAnswer: userAnswer,
      isCorrect: compareAnswerCharacterByCharacter(
        userAnswer,
        questions[index].solution,
      ),
    );
  });
}
