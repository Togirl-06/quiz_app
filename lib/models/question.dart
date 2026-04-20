class Question {
  final String question;
  final String correctAnswer;
  final List<String> incorrectAnswers;
  final String difficulty;
  final String category;

  Question({
    required this.question,
    required this.correctAnswer,
    required this.incorrectAnswers,
    required this.difficulty,
    required this.category,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: _decode((json['question'] as String?) ?? ''),
      correctAnswer: _decode((json['correct_answer'] as String?) ?? ''),
      incorrectAnswers: ((json['incorrect_answers'] as List<dynamic>?) ?? <dynamic>[])
          .map((dynamic e) => _decode(e.toString()))
          .toList(),
      difficulty: (json['difficulty'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
    );
  }

  static String _decode(String text) {
    return text
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }

  List<String> get allAnswers {
    final List<String> list = <String>[...incorrectAnswers, correctAnswer];
    list.shuffle();
    return list;
  }
}
