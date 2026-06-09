import 'package:flutter_test/flutter_test.dart';
import 'package:learny/services/lesson_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LessonRepository loads bundled lesson files', () async {
    final lessons = await LessonRepository().loadAllLessons();

    expect(lessons.sectors, isNotEmpty);
    expect(lessons.sectors.first.lessons, isNotEmpty);
  });
}
