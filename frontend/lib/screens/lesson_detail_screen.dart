import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/screens/lesson_test_screen.dart';
import 'package:learny/screens/lesson_word_practice_screen.dart';
import 'package:learny/theme/app_colors.dart';

class LessonDetailScreen extends StatelessWidget {
  const LessonDetailScreen({
    super.key,
    required this.sector,
    required this.lesson,
  });

  final int sector;
  final LessonEntry lesson;

  @override
  Widget build(BuildContext context) {
    final wordPairs = lesson.wordPairs;
    final showPractice = lesson.hasPractice && wordPairs.isNotEmpty;
    final showTest = lesson.hasTest;

    return Scaffold(
      appBar: learnyAppBar(
        context,
        title: lesson.header,
        subtitle: lesson.type.isNotEmpty ? lesson.type : null,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lesson.text.isNotEmpty)
              Text(
                lesson.text,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            if (lesson.hasRule) ...[
              if (lesson.text.isNotEmpty) const SizedBox(height: 16),
              Text(
                lesson.rule,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: showPractice || showTest
          ? SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showPractice) ...[
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LessonWordPracticeScreen(
                              lesson: lesson,
                              wordPairs: wordPairs,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize:
                            const Size.fromHeight(kActionButtonHeight),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(kActionButtonBorderRadius),
                        ),
                        side: BorderSide(color: kTimelineBlue),
                        foregroundColor: kTimelineBlue,
                        textStyle: const TextStyle(
                          fontSize: kActionButtonFontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      child: const Text('PRACTICE WORDS'),
                    ),
                    if (showTest) const SizedBox(height: 12),
                  ],
                  if (showTest)
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LessonTestScreen(
                              sector: sector,
                              lesson: lesson,
                            ),
                          ),
                        );
                      },
                      style: learnyActionButtonStyle(),
                      child: const Text('START TEST'),
                    ),
                ],
              ),
            )
          : null,
    );
  }
}
