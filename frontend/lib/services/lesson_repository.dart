import 'package:flutter/services.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/services/lesson_parser.dart';

class LessonRepository {
  LessonRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String lessonsAssetDir = 'data/lessons';

  final AssetBundle _bundle;

  Future<AllLessonsResponse> loadAllLessons() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final lessonAssets = manifest
        .listAssets()
        .where((path) => path.startsWith('$lessonsAssetDir/'));

    final filesByFilename = <String, String>{};
    for (final assetPath in lessonAssets) {
      final filename = assetPath.split('/').last;
      filesByFilename[filename] = await _bundle.loadString(assetPath);
    }

    if (filesByFilename.isEmpty) {
      throw Exception('No lesson files found in $lessonsAssetDir.');
    }

    return LessonParser.parseAllLessons(filesByFilename);
  }
}
