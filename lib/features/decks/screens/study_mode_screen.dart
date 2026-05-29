import 'package:flutter/material.dart';

import '../../../core/constants/demo_subjects.dart';

class StudyModeScreen extends StatefulWidget {
  static const routeName = '/study-mode';
  const StudyModeScreen({super.key});

  @override
  State<StudyModeScreen> createState() => _StudyModeScreenState();
}

class _StudyModeScreenState extends State<StudyModeScreen> {
  int currentIndex = 0;
  bool showAnswer = false;

  void nextCard(int total) {
    if (currentIndex < total - 1) {
      setState(() {
        currentIndex++;
        showAnswer = false;
      });
    }
  }

  void previousCard() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        showAnswer = false;
      });
    }
  }

  void resetCards() {
    setState(() {
      currentIndex = 0;
      showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final deck = ModalRoute.of(context)?.settings.arguments as DemoSubject?;

    if (deck == null || deck.cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Study Mode')),
        body: const Center(
          child: Text('No cards available.'),
        ),
      );
    }

    final card = deck.cards[currentIndex];
    final total = deck.cards.length;
    final progress = (currentIndex + 1) / total;

    const Color accentColor = Color(0xFFFF006E);
    const Color purpleColor = Color(0xFF8338EC);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Mode'),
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
                    color: accentColor.withValues(alpha: 0.25),
                    blurRadius: 22,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    color: Colors.white,
                    size: 42,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    deck.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${deck.subject} • Card ${currentIndex + 1} of $total',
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
            const SizedBox(height: 26),
            GestureDetector(
              onTap: () {
                setState(() {
                  showAnswer = !showAnswer;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                  border: Border.all(
                    color: showAnswer
                        ? purpleColor.withValues(alpha: 0.35)
                        : accentColor.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: showAnswer
                          ? purpleColor.withValues(alpha: 0.12)
                          : accentColor.withValues(alpha: 0.12),
                      child: Icon(
                        showAnswer
                            ? Icons.check_circle_outline
                            : Icons.help_outline,
                        color: showAnswer ? purpleColor : accentColor,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      showAnswer ? 'Answer' : 'Question',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      showAnswer ? card.answer : card.question,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      showAnswer
                          ? 'Tap card to hide answer'
                          : 'Tap card to reveal answer',
                      style: const TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: currentIndex == 0 ? null : previousCard,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: currentIndex == total - 1
                        ? null
                        : () => nextCard(total),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: resetCards,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restart deck'),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: accentColor.withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.tips_and_updates_outlined,
                    color: accentColor,
                  ),
                ),
                title: const Text(
                  'Study tip',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: const Text(
                  'Try to answer before revealing the card. Then use Duel mode to test yourself.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
