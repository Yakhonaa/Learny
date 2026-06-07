import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/models/test_result.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/screens/lesson_test_result_screen.dart';

class LessonTestScreen extends StatefulWidget {
  const LessonTestScreen({
    super.key,
    required this.sector,
    required this.lesson,
  });

  final int sector;
  final LessonEntry lesson;

  @override
  State<LessonTestScreen> createState() => _LessonTestScreenState();
}

class _LessonTestScreenState extends State<LessonTestScreen> {
  late final List<TestQuestion> _questions = widget.lesson.testQuestions;
  late final List<TextEditingController> _answerControllers = List.generate(
    _questions.length,
    (_) => TextEditingController(),
  );

  @override
  void dispose() {
    for (final controller in _answerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submitTest() {
    final results = gradeTestAnswers(
      _questions,
      _answerControllers.map((controller) => controller.text).toList(),
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonTestResultScreen(
          sector: widget.sector,
          lessonNumber: widget.lesson.lesson,
          results: results,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LearnyPopToMainScope(
      child: Scaffold(
        appBar: learnyAppBar(context),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Test for sector ${widget.sector} Lesson ${widget.lesson.lesson}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < _questions.length; i++) ...[
              _QuestionBlock(
                question: _questions[i],
                controller: _answerControllers[i],
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _submitTest,
              child: const Text('Submit'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({
    required this.question,
    required this.controller,
  });

  final TestQuestion question;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${question.index}. ${question.problem}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Your answer',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
