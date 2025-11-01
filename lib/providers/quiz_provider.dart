import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Question Model
class Question {
  final String question;
  final String correctAnswer;
  final List<String> allAnswers;

  Question({
    required this.question,
    required this.correctAnswer,
    required this.allAnswers,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    List<String> answers = List<String>.from(json['incorrect_answers']);
    answers.add(json['correct_answer']);
    answers.shuffle();
    return Question(
      question: json['question'],
      correctAnswer: json['correct_answer'],
      allAnswers: answers,
    );
  }
}

class QuizProvider with ChangeNotifier {
  List<Question> questions = [];
  int currentIndex = 0;
  int score = 0;
  bool answered = false;
  String selectedAnswer = '';
  bool loading = false;
  String? error;

  // Timer
  Timer? _timer;
  int timeLeft = 20;

  int categoryId = 0;
  String categoryName = "";
  int amount = 10;
  String difficulty = "any";
  String type = "multiple";

  void startLoading() {
    loading = true;
    error = null;
    notifyListeners();
  }

  Future<void> fetchQuestions({
    required int amount,
    required int categoryId,
    required String difficulty,
    required String type,
    required String categoryName,
  }) async {
    this.amount = amount;
    this.categoryId = categoryId;
    this.difficulty = difficulty;
    this.type = type;
    this.categoryName = categoryName;

    startLoading();

    print(type);

    try {
      // ✅ Build URL Correctly
      String url =
          "https://opentdb.com/api.php?amount=$amount&category=$categoryId";

      if (difficulty != "any") {
        url += "&difficulty=$difficulty";
      }

      url += "&type=$type";

      print(url);

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // ✅ Check if no questions returned
        if (data['results'].isEmpty) {
          throw Exception("No questions found. Try a different configuration.");
        }

        questions = (data['results'] as List)
            .map((q) => Question.fromJson(q))
            .toList();

        currentIndex = 0;
        score = 0;
        answered = false;
        selectedAnswer = '';
        timeLeft = 20;
        loading = false;
        notifyListeners();
        startTimer();
      } else {
        throw Exception("Failed to load questions");
      }
    } catch (e) {
      loading = false;
      error = e.toString();
      notifyListeners();
    }
  }

  void startTimer() {
    _timer?.cancel();
    timeLeft = 20;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft > 0) {
        timeLeft--;
      } else {
        selectAnswer(''); // Timeout counts as wrong
      }
      notifyListeners();
    });
  }

  void selectAnswer(String answer) {
    if (answered) return;
    answered = true;
    selectedAnswer = answer;

    if (answer == questions[currentIndex].correctAnswer) {
      score++;
    }

    _timer?.cancel();
    notifyListeners();
  }

  void nextQuestion() {
    answered = false;
    selectedAnswer = '';
    currentIndex++;
    if (currentIndex < questions.length) {
      startTimer();
    }
    notifyListeners();
  }

  void disposeQuiz() {
    _timer?.cancel();
  }
}
