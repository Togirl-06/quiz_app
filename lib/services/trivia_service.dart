import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/question.dart';

class TriviaService {
  static const String _baseUrl = 'https://opentdb.com/api.php';

  static Future<List<Question>> fetchQuestions({
    int amount = 10,
    int category = 9,
    String difficulty = 'easy',
    String type = 'multiple',
  }) async {
    final Uri uri = Uri.parse(
      '$_baseUrl?amount=$amount&category=$category'
      '&difficulty=$difficulty&type=$type',
    );

    try {
      final http.Response response =
          await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('HTTP error: ${response.statusCode}');
      }

      final Map<String, dynamic> data =
          json.decode(response.body) as Map<String, dynamic>;
      final int code = (data['response_code'] as int?) ?? -1;
      if (code != 0) {
        throw Exception('API response_code: $code');
      }

      final List<dynamic> results = (data['results'] as List<dynamic>?) ?? <dynamic>[];
      return results
          .map((dynamic e) => Question.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Could not load questions: $e');
    }
  }
}
