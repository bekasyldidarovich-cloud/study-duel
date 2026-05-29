import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../system/screens/home_shell.dart';

class DuelResultScreen extends StatefulWidget {
  static const routeName = '/duel-result';
  const DuelResultScreen({super.key});

  @override
  State<DuelResultScreen> createState() => _DuelResultScreenState();
}

class _DuelResultScreenState extends State<DuelResultScreen> {
  bool statsSaved = false;

  Future<void> saveStats({
    required bool won,
  }) async {
    if (statsSaved) return;

    statsSaved = true;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    await userRef.set({
      'totalDuels': FieldValue.increment(1),
      'wins': won ? FieldValue.increment(1) : FieldValue.increment(0),
      'streak': FieldValue.increment(1),
      'lastDuelAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    int myScore = 0;
    int opponentScore = 0;
    String deckTitle = 'Duel';
    List review = [];

    if (args is Map) {
      myScore = args['myScore'] ?? 0;
      opponentScore = args['opponentScore'] ?? 0;
      deckTitle = args['deckTitle'] ?? 'Duel';
      review = args['review'] ?? [];
    }

    final bool won = myScore >= opponentScore;
    final int totalQuestions = review.length;
    final int correctAnswers =
        review.where((item) => item['isCorrect'] == true).length;

    final double accuracy =
        totalQuestions == 0 ? 0 : correctAnswers / totalQuestions;

    Future.microtask(() {
      saveStats(won: won);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Duel Result'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFF006E),
                  Color(0xFF8338EC),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF006E).withValues(alpha: 0.25),
                  blurRadius: 22,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  won ? Icons.emoji_events_outlined : Icons.refresh_outlined,
                  color: Colors.white,
                  size: 76,
                ),
                const SizedBox(height: 16),
                Text(
                  won ? 'You won 🏆' : 'Try again',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  deckTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    '$myScore : $opponentScore',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _ResultStatCard(
                  icon: Icons.check_circle_outline,
                  value: '$correctAnswers',
                  label: 'Correct',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ResultStatCard(
                  icon: Icons.quiz_outlined,
                  value: '$totalQuestions',
                  label: 'Questions',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ResultStatCard(
                  icon: Icons.percent_outlined,
                  value: '${(accuracy * 100).round()}%',
                  label: 'Accuracy',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Answer Review',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'See what you answered correctly and what needs more practice.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 14),
          if (review.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('No review data'),
                subtitle: Text('Complete a duel to see answer details.'),
              ),
            ),
          for (int i = 0; i < review.length; i++)
            _ReviewCard(
              number: i + 1,
              question: review[i]['question'] ?? '',
              selectedAnswer: review[i]['selectedAnswer'] ?? '',
              correctAnswer: review[i]['correctAnswer'] ?? '',
              isCorrect: review[i]['isCorrect'] == true,
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                HomeShell.routeName,
                (route) => false,
              );
            },
            icon: const Icon(Icons.home_outlined),
            label: const Text('Back to Home'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _ResultStatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(
              icon,
              color: accentColor,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final int number;
  final String question;
  final String selectedAnswer;
  final String correctAnswer;
  final bool isCorrect;

  const _ReviewCard({
    required this.number,
    required this.question,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = isCorrect ? Colors.green : Colors.red;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: statusColor.withValues(alpha: 0.12),
              child: Icon(
                isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question $number',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    question,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your answer: $selectedAnswer',
                    style: TextStyle(
                      color: isCorrect ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Correct answer: $correctAnswer',
                    style: const TextStyle(
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
