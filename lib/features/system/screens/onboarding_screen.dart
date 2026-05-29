import 'package:flutter/material.dart';

import '../../auth/screens/login_screen.dart';

class OnboardingScreen extends StatelessWidget {
  static const routeName = '/onboarding';
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      'Create flashcards',
      'Challenge friends',
      'Win duels and keep streaks',
    ];

    return Scaffold(
      body: PageView.builder(
        itemCount: pages.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  pages[index],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 32),
                if (index == pages.length - 1)
                  FilledButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                        context, LoginScreen.routeName),
                    child: const Text('Start'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
