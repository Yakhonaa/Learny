import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learny/services/lesson_repository.dart';
import 'package:learny/services/test_score_store.dart';
import 'package:learny/theme/system_ui_style.dart';
import 'package:learny/screens/home_shell.dart';
import 'package:learny/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  applySystemUiOverlay();

  final lessons = await LessonRepository().loadAllLessons();
  await TestScoreStore.markFirstNLessonsComplete(
    lessons: lessons,
    count: 15,
  );

  runApp(const LearnyApp());
}

class LearnyApp extends StatelessWidget {
  const LearnyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kSystemUiOverlay,
      child: MaterialApp(
        title: 'Learny',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
          scaffoldBackgroundColor: Color.fromRGBO(246, 249, 252, 1),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            systemOverlayStyle: kSystemUiOverlay,
          ),
          textTheme: const TextTheme(
            titleMedium: TextStyle(
              color: kHeaderTextColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: kTimelineBlue,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        home: const HomeShell(),
      ),
    );
  }
}
