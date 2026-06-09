import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:learny/models/lesson.dart';

/// Legacy HTTP client for the Spring backend. The app loads lessons offline via
/// [LessonRepository] instead; this class is kept for the unused backend.
class LessonApi {
  LessonApi({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? '',
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<AllLessonsResponse> fetchAllLessons() async {
    final uri = Uri.parse('$baseUrl/api/lessons');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      return AllLessonsResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception('Server error (${response.statusCode}).');
  }
}
