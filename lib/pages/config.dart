import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';

class QuizConfigPage extends StatefulWidget {
  const QuizConfigPage({super.key});

  @override
  State<QuizConfigPage> createState() => _QuizConfigPageState();
}

class _QuizConfigPageState extends State<QuizConfigPage> {
  int amount = 10;
  String difficulty = "any";
  String type = "multiple";

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final categoryId = args?['categoryId'] ?? 9;
    final categoryName = args?['categoryName'] ?? "General Knowledge";

    return Scaffold(

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150,
              child: Image.asset(
                'lib/assets/images/d91fc00103eacde62bc2e904751ee7603f7fa9f8.png',
                fit: BoxFit.contain,
              ),
            ),
            Text(
              "Quizzical",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 48, 48, 48),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Configuration",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: const Color.fromARGB(255, 48, 48, 48),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "$categoryName",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: const Color.fromARGB(255, 48, 48, 48),
                letterSpacing: 2,
              ),
            ),
            Text(
              "Number of Questions: $amount",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: amount.toDouble(),
              min: 1,
              max: 50,
              divisions: 49,
              label: "$amount",
              onChanged: (value) => setState(() => amount = value.toInt()),
            ),
            const SizedBox(height: 16),
            Text(
              "Difficulty level :",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey.shade400, // 👈 border color
                  width: 1.5, // 👈 border width
                ),
                borderRadius: BorderRadius.circular(8), // 👈 rounded corners
              ),
              child: DropdownButton<String>(
                value: difficulty,
                isExpanded: true, // 👈 makes dropdown fill container width
                underline: const SizedBox(), // 👈 removes default underline
                items: const [
                  DropdownMenuItem(value: "any", child: Text("Any Difficulty")),
                  DropdownMenuItem(value: "easy", child: Text("Easy")),
                  DropdownMenuItem(value: "medium", child: Text("Medium")),
                  DropdownMenuItem(value: "hard", child: Text("Hard")),
                ],
                onChanged: (value) => setState(() => difficulty = value!),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Question Type:",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey.shade400, // 👈 border color
                  width: 1.5, // 👈 border width
                ),
                borderRadius: BorderRadius.circular(8), // 👈 rounded corners
              ),
              child: DropdownButton<String>(
                value: type,
                isExpanded: true, // 👈 makes the dropdown fill the full width
                underline: const SizedBox(), // 👈 hides default underline
                items: const [
                  DropdownMenuItem(value: "multiple", child: Text("Multiple")),
                  DropdownMenuItem(
                    value: "boolean",
                    child: Text("True / False"),
                  ),
                ],
                onChanged: (value) => setState(() => type = value!),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () async {
                await quizProvider.fetchQuestions(
                  amount: amount,
                  categoryId: categoryId,
                  difficulty: difficulty,
                  type: type,
                  categoryName: categoryName,
                );
                if (quizProvider.error == null) {
                  Navigator.pushReplacementNamed(context, '/quiz');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Failed to load questions: ${quizProvider.error}",
                      ),
                    ),
                  );
                }
              },
              child: const Text("Start Quiz"),
            ),
          ],
        ),
      ),
    );
  }
}
