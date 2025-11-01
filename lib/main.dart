import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/category_provider.dart';
import 'providers/quiz_provider.dart';
import 'pages/category.dart';
import 'pages/config.dart';
import 'pages/quiz.dart';
import 'pages/welcome.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Quizzical",
      initialRoute: '/',
      routes: {
        '/': (_) => const WelcomePage(),
        // '/': (_) => const QuizConfigPage(),
        '/category_selection': (_) => const CategorySelectionPage(),
        '/quiz_config': (_) => const QuizConfigPage(),
        '/quiz': (_) => const QuizPage(),
      },
    );
  }
}
