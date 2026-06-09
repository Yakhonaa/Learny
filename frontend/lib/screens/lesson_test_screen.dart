import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/models/test_result.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/screens/lesson_test_result_screen.dart';
import 'package:learny/theme/app_colors.dart';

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

  String get _appBarTitle =>
      'Test for sector ${widget.sector} Lesson ${widget.lesson.lesson}';

  @override
  Widget build(BuildContext context) {
    return LearnyPopToMainScope(
      child: Scaffold(
        appBar: learnyAppBar(context, title: _appBarTitle),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
              style: learnyActionButtonStyle(),
              child: const Text('SUBMIT'),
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

  static const Color _cardBackground = Color.fromRGBO(246, 249, 252, 1);

  InputDecoration _answerDecoration(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outlineVariant;

    return InputDecoration(
      hintText: 'Your answer',
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      border: UnderlineInputBorder(
        borderSide: BorderSide(color: outline),
      ),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: outline),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: kTimelineBlue, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outlineVariant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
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
            decoration: _answerDecoration(context),
          ),
        ],
      ),
    );
  }
}
