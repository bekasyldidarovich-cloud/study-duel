import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/demo_subjects.dart';
import 'duel_result_screen.dart';

class DuelGameScreen extends StatefulWidget {
  static const routeName = '/duel-game';
  const DuelGameScreen({super.key});

  @override
  State<DuelGameScreen> createState() => _DuelGameScreenState();
}

class _DuelGameScreenState extends State<DuelGameScreen> {
  bool finishing = false;

  final List<Map<String, dynamic>> review = [];
  final Map<int, List<String>> cachedOptions = {};

  static const int questionLimit = 10;

  List<String> buildOptions(DemoSubject deck, int currentIndex) {
    if (cachedOptions.containsKey(currentIndex)) {
      return cachedOptions[currentIndex]!;
    }

    final correctAnswer = deck.cards[currentIndex].answer;

    final wrongAnswers = deck.cards
        .where((card) => card.answer != correctAnswer)
        .map((card) => card.answer)
        .take(3)
        .toList();

    final options = [
      correctAnswer,
      ...wrongAnswers,
    ];

    while (options.length < 4) {
      options.add('Not sure');
    }

    options.shuffle();
    cachedOptions[currentIndex] = options;

    return options;
  }

  Future<void> selectAnswer({
    required String duelId,
    required DemoSubject deck,
    required String selectedAnswer,
    required int currentIndex,
    required int score1,
    required int score2,
  }) async {
    final correctAnswer = deck.cards[currentIndex].answer;
    final question = deck.cards[currentIndex].question;
    final isCorrect = selectedAnswer == correctAnswer;

    review.add({
      'question': question,
      'selectedAnswer': selectedAnswer,
      'correctAnswer': correctAnswer,
      'isCorrect': isCorrect,
    });

    final maxQuestions =
        deck.cards.length < questionLimit ? deck.cards.length : questionLimit;

    final isLastQuestion = currentIndex >= maxQuestions - 1;

    final newScore1 = isCorrect ? score1 + 1 : score1;
    final newScore2 = isCorrect ? score2 : score2 + 1;

    final duelRef = FirebaseFirestore.instance.collection('duels').doc(duelId);

    if (isLastQuestion) {
      setState(() {
        finishing = true;
      });

      await duelRef.update({
        'score1': newScore1,
        'score2': newScore2,
        'status': 'finished',
        'finishedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        DuelResultScreen.routeName,
        arguments: {
          'myScore': newScore1,
          'opponentScore': newScore2,
          'deckTitle': deck.title,
          'review': review,
        },
      );

      return;
    }

    await duelRef.update({
      'score1': newScore1,
      'score2': newScore2,
      'currentQuestionIndex': currentIndex + 1,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is! Map) {
      return Scaffold(
        appBar: AppBar(title: const Text('Duel Game')),
        body: const Center(
          child: Text('No duel selected.'),
        ),
      );
    }

    final duelId = args['duelId'] as String?;
    final deck = args['deck'] as DemoSubject?;

    if (duelId == null || deck == null || deck.cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Duel Game')),
        body: const Center(
          child: Text('Invalid duel data.'),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('duels')
          .doc(duelId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Duel Game')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load duel.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Duel Game')),
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final data = snapshot.data!.data();

        if (data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Duel Game')),
            body: const Center(
              child: Text('Duel not found.'),
            ),
          );
        }

        final score1 = data['score1'] ?? 0;
        final score2 = data['score2'] ?? 0;
        final currentIndex = data['currentQuestionIndex'] ?? 0;
        final status = data['status'] ?? 'active';

        final maxQuestions = deck.cards.length < questionLimit
            ? deck.cards.length
            : questionLimit;

        final safeIndex =
            currentIndex >= maxQuestions ? maxQuestions - 1 : currentIndex;

        final card = deck.cards[safeIndex];
        final options = buildOptions(deck, safeIndex);
        final progress = (safeIndex + 1) / maxQuestions;

        if (status == 'finished' && !finishing) {
          Future.microtask(() {
            if (!context.mounted) return;

            Navigator.pushReplacementNamed(
              context,
              DuelResultScreen.routeName,
              arguments: {
                'myScore': score1,
                'opponentScore': score2,
                'deckTitle': deck.title,
                'review': review,
              },
            );
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('You $score1 : $score2 Friend'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.bolt,
                        color: Colors.white,
                        size: 42,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        deck.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Question ${safeIndex + 1} of $maxQuestions',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: Colors.white24,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Question',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          card.question,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Choose the correct answer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _AnswerOption(
                      label: String.fromCharCode(65 + i),
                      answer: options[i],
                      disabled: finishing,
                      onTap: () {
                        selectAnswer(
                          duelId: duelId,
                          deck: deck,
                          selectedAnswer: options[i],
                          currentIndex: safeIndex,
                          score1: score1,
                          score2: score2,
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.sync),
                    title: const Text(
                      'Real-time sync active',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text('Duel ID: $duelId'),
                  ),
                ),
                if (finishing) ...[
                  const SizedBox(height: 20),
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AnswerOption extends StatelessWidget {
  final String label;
  final String answer;
  final bool disabled;
  final VoidCallback onTap;

  const _AnswerOption({
    required this.label,
    required this.answer,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: disabled ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: accentColor.withValues(alpha: 0.12),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  answer,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
