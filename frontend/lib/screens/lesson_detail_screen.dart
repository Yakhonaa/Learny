import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/screens/lesson_test_screen.dart';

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
      appBar: learnyAppBar(context, title: lesson.header),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(
          lesson.text,
          style: Theme.of(context).textTheme.bodyLarge,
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
                child: const Text('Start test'),
              ),
            )
          : null,
    );
  }
}
