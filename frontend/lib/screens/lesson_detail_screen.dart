import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/screens/lesson_test_screen.dart';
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
    return Scaffold(
      appBar: learnyAppBar(
        context,
        title: lesson.header,
        subtitle: lesson.type.isNotEmpty ? lesson.type : null,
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
      bottomNavigationBar: lesson.hasTest
          ? SafeArea(
              minimum: const EdgeInsets.all(16),
              child: FilledButton(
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
            )
          : null,
    );
  }
}
