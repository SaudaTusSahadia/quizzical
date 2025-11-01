import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../providers/quiz_provider.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    Provider.of<QuizProvider>(context, listen: false).disposeQuiz();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

      if (args != null) {
        final quizProv = Provider.of<QuizProvider>(context, listen: false);
        quizProv.fetchQuestions(
          amount: args['amount'] ?? quizProv.amount,
          categoryId: args['categoryId'] ?? quizProv.categoryId,
          difficulty: args['difficulty'] ?? quizProv.difficulty,
          type: args['type'] ?? quizProv.type,
          categoryName: args['categoryName'] ?? quizProv.categoryName,
        );
      }
      _initialized = true;
    }
  }

  Future<void> _playSound(bool correct) async {
    try {
      await _audioPlayer.stop();
      // Load the audio bytes from the asset bundle and play them. This
      // avoids relying on AssetSource path resolution and works even when
      // assets live under `lib/`.
      final assetPath = correct
          ? 'lib/assets/sounds/correct.mp3'
          : 'lib/assets/sounds/wrong.mp3';
      final bytes = await rootBundle.load(assetPath);
      await _audioPlayer.play(BytesSource(bytes.buffer.asUint8List()));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final quiz = Provider.of<QuizProvider>(context);

    if (quiz.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (quiz.error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(quiz.error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  quiz.fetchQuestions(
                    amount: quiz.amount,
                    categoryId: quiz.categoryId,
                    difficulty: quiz.difficulty,
                    type: quiz.type,
                    categoryName: quiz.categoryName,
                  );
                },
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (quiz.currentIndex >= quiz.questions.length) {
      final double percentage =
          (quiz.score / quiz.questions.length) * 100; // calculate %
      final bool passed = percentage >= 33;

      return Scaffold(
        backgroundColor: passed ? Colors.green.shade50 : Colors.red.shade50,
        appBar: AppBar(
          title: const Text("Quiz Finished"),
          // backgroundColor: passed ? Colors.green : Colors.redAccent,
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 200,
                  child: passed
                      ? Image.asset(
                          'lib/assets/images/ed368cda821e9c6c4194a99c5efbfb204c996255.png',
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          'lib/assets/images/d91fc00103eacde62bc2e904751ee7603f7fa9f8.png',
                          fit: BoxFit.contain,
                        ),
                ),

                const SizedBox(height: 20),
                Text(
                  passed ? "🎉 Congratulations!" : "💪 Keep Trying!",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: passed ? Colors.green.shade800 : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 10),
                // Text(
                //   "Your Score: ${quiz.score}/${quiz.questions.length}",
                //   style: const TextStyle(
                //     fontSize: 20,
                //     fontWeight: FontWeight.w500,
                //   ),
                // ),
                // 📦 Replace LinearProgressIndicator with this:
                Container(
                  width: 250,
                  height: 90,
                  decoration: BoxDecoration(
                    color: passed ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(
                      16,
                    ), // 👈 square box with rounded edges
                    border: Border.all(
                      color: passed ? Colors.green : Colors.redAccent,
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(2, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${((quiz.score / quiz.questions.length) * 100).toStringAsFixed(0)}%",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: passed ? Colors.green : Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          passed ? "Passed" : "Failed",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: passed ? Colors.green : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  passed
                      ? "You've got a great foundation. Ready to try a different category?"
                      : "Dont give up!Practice  makes perfect. Try again to  improveyour score",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: passed ? Colors.green.shade800 : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 20),

                // LinearProgressIndicator(
                //   value: quiz.score / quiz.questions.length,
                //   backgroundColor: Colors.grey.shade300,
                //   color: passed ? Colors.green : Colors.redAccent,
                //   minHeight: 10,
                //   borderRadius: BorderRadius.circular(10),
                // ),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: passed ? Colors.green : Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  icon: const Icon(Icons.replay),
                  label: const Text(
                    "Play Again",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = quiz.questions[quiz.currentIndex];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          quiz.categoryName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (quiz.currentIndex + 1) / quiz.questions.length,
            color: Colors.blueAccent,
            backgroundColor: Colors.grey.shade300,
          ),
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          /// 💡 Main Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Question ${quiz.currentIndex + 1}/${quiz.questions.length}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "⏰ ${quiz.timeLeft}s",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                          ),
                        ),

                        /// 🎉 Confetti on Top
                        ConfettiWidget(
                          confettiController: _confettiController,
                          blastDirectionality: BlastDirectionality.explosive,
                          emissionFrequency: 0.05,
                          numberOfParticles: 100,
                          gravity: 0.5,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      question.question,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...question.allAnswers.map((answer) {
                      Color color = Colors.blueAccent;
                      if (quiz.answered) {
                        if (answer == question.correctAnswer) {
                          color = Colors.green;
                        } else if (answer == quiz.selectedAnswer) {
                          color = Colors.red;
                        } else {
                          color = Colors.grey.shade400;
                        }
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color,
                            padding: const EdgeInsets.all(16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: quiz.answered
                              ? null
                              : () {
                                  final isCorrect =
                                      answer == question.correctAnswer;
                                  quiz.selectAnswer(answer);
                                  if (isCorrect) {
                                    _confettiController.play();
                                    _playSound(true);
                                  } else {
                                    _playSound(false);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          "❌ Wrong answer! Try next.",
                                        ),
                                        backgroundColor: Colors.redAccent,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                          child: Text(
                            answer,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    if (quiz.answered)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          quiz.nextQuestion();
                        },
                        icon: const Icon(Icons.navigate_next),
                        label: Text(
                          quiz.currentIndex + 1 == quiz.questions.length
                              ? "Finish"
                              : "Next Question",
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
