import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/trivia_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> _questions = <Question>[];
  int _currentIndex = 0;
  int _score = 0;
  bool _loading = true;
  bool _answered = false;
  String? _selectedAnswer;
  List<String> _shuffledAnswers = <String>[];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final List<Question> qs = await TriviaService.fetchQuestions(amount: 10);
      if (!mounted) {
        return;
      }
      setState(() {
        _questions = qs;
        _currentIndex = 0;
        _score = 0;
        _loading = false;
        _prepareQuestion();
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = e.toString();
        _loading = false;
      });
    }
  }

  void _prepareQuestion() {
    if (_currentIndex < _questions.length) {
      _shuffledAnswers = _questions[_currentIndex].allAnswers;
      _answered = false;
      _selectedAnswer = null;
    }
  }

  void _onAnswerTap(String answer) {
    if (_answered) {
      return;
    }

    final Question q = _questions[_currentIndex];
    final bool isCorrect = answer == q.correctAnswer;

    setState(() {
      _selectedAnswer = answer;
      _answered = true;
      if (isCorrect) {
        _score++;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isCorrect ? 'Correct!' : 'Wrong! Correct: ${q.correctAnswer}',
        ),
        backgroundColor: isCorrect ? Colors.green.shade700 : Colors.red.shade700,
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    Future<void>.delayed(const Duration(milliseconds: 1500), _nextQuestion);
  }

  void _nextQuestion() {
    if (!mounted) {
      return;
    }

    if (_currentIndex + 1 >= _questions.length) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: _score,
            total: _questions.length,
          ),
        ),
      );
      return;
    }

    setState(() {
      _currentIndex++;
      _prepareQuestion();
    });
  }

  Color _buttonColor(String option) {
    if (!_answered) {
      return Colors.white;
    }
    final String correct = _questions[_currentIndex].correctAnswer;
    if (option == correct) {
      return Colors.green.shade100;
    }
    if (option == _selectedAnswer) {
      return Colors.red.shade100;
    }
    return Colors.grey.shade100;
  }

  Color _buttonBorder(String option) {
    if (!_answered) {
      return Colors.grey.shade300;
    }
    final String correct = _questions[_currentIndex].correctAnswer;
    if (option == correct) {
      return Colors.green.shade400;
    }
    if (option == _selectedAnswer) {
      return Colors.red.shade400;
    }
    return Colors.grey.shade300;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Image.asset(
                'assets/images/loading_state.png',
                width: 92,
                height: 92,
              ),
              const SizedBox(height: 12),
              const Text('Loading quiz questions...'),
              const SizedBox(height: 14),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Image.asset(
                  'assets/icons/wrong_badge.png',
                  width: 52,
                  height: 52,
                ),
                const SizedBox(height: 12),
                Text(
                  'Error loading questions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(_errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _loading = true;
                      _errorMessage = null;
                    });
                    _loadQuestions();
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.refresh),
                      SizedBox(width: 8),
                      Text('Retry'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final Question q = _questions[_currentIndex];
    final double progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_currentIndex + 1} / ${_questions.length}'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Score: $_score',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            color: Colors.teal.shade600,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    children: <Widget>[
                      Chip(
                        label: Text(
                          q.category,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Chip(
                        label: Text(
                          q.difficulty.toUpperCase(),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    q.question,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  ..._shuffledAnswers.map(
                    (String opt) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: _buttonColor(opt),
                          border: Border.all(color: _buttonBorder(opt), width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: _answered ? null : () => _onAnswerTap(opt),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 18,
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    opt,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                if (_answered && opt == q.correctAnswer)
                                  Image.asset(
                                    'assets/icons/correct_badge.png',
                                    width: 24,
                                    height: 24,
                                  ),
                                if (_answered &&
                                    opt == _selectedAnswer &&
                                    opt != q.correctAnswer)
                                  Image.asset(
                                    'assets/icons/wrong_badge.png',
                                    width: 24,
                                    height: 24,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
