import 'package:flutter/material.dart';
import 'package:learny/models/test_result.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/services/test_score_store.dart';

class LessonTestResultScreen extends StatefulWidget {
  const LessonTestResultScreen({
    super.key,
    required this.sector,
    required this.lessonNumber,
    required this.results,
  });

  final int sector;
  final int lessonNumber;
  final List<TestAnswerResult> results;

  @override
  State<LessonTestResultScreen> createState() => _LessonTestResultScreenState();
}

class _LessonTestResultScreenState extends State<LessonTestResultScreen> {
  @override
  void initState() {
    super.initState();
    _saveScore();
  }

  Future<void> _saveScore() async {
    final correctCount =
        widget.results.where((result) => result.isCorrect).length;
    await TestScoreStore.saveScore(
      sector: widget.sector,
      lesson: widget.lessonNumber,
      correctCount: correctCount,
      totalCount: widget.results.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final correctCount =
        widget.results.where((result) => result.isCorrect).length;
    final totalCount = widget.results.length;

    return LearnyPopToMainScope(
      child: Scaffold(
        appBar: learnyAppBar(context),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Test for sector ${widget.sector} Lesson ${widget.lessonNumber}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              '$correctCount/$totalCount correct answers',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 24),
            for (final result in widget.results) ...[
              _ResultBlock(result: result),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultBlock extends StatelessWidget {
  const _ResultBlock({required this.result});

  final TestAnswerResult result;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCorrect = result.isCorrect;

    return Card(
      color: isCorrect
          ? colorScheme.primaryContainer.withValues(alpha: 0.35)
          : colorScheme.errorContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? colorScheme.primary : colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${result.question.index}. ${result.question.problem}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your answer: ${result.userAnswer.trim().isEmpty ? '—' : result.userAnswer}',
            ),
            Text('Correct answer: ${result.question.solution}'),
          ],
        ),
      ),
    );
  }
}
