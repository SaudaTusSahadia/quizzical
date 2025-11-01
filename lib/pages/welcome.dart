import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isLarge = constraints.maxWidth > 600;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Illustration (Premium Style)
                  SizedBox(
                    height: isLarge ? 300 : 200,
                    child: Image.asset(
                      'lib/assets/images/8a9d4701cde00817e3c625820c32473cdeea87d6.png',
                      fit: BoxFit.contain,
                    ),
                  ),

                  // const SizedBox(height: 60),
                  Text(
                    "Quizzical",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isLarge ? 64 : 42,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 0, 0, 37),
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    "Sauda Tus Sahadia",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isLarge ? 30 : 20,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 0, 0, 37),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 100),
                  // Start Button (Navigates to Category Page)
                  SizedBox(
                    width: isLarge ? 250 : double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(150, 2, 111, 117),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 6,
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/category_selection');
                      },
                      child: const Text(
                        "Start Quiz",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
