import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/demo_subjects.dart';
import 'duel_game_screen.dart';

class DuelLobbyScreen extends StatefulWidget {
  static const routeName = '/duel-lobby';
  const DuelLobbyScreen({super.key});

  @override
  State<DuelLobbyScreen> createState() => _DuelLobbyScreenState();
}

class _DuelLobbyScreenState extends State<DuelLobbyScreen> {
  bool loading = false;
  String? error;

  Future<void> createDuel(DemoSubject deck) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        error = 'Please login first.';
      });
      return;
    }

    if (deck.cards.isEmpty) {
      setState(() {
        error = 'This deck has no questions.';
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final duelDoc = await FirebaseFirestore.instance.collection('duels').add({
        'player1': user.uid,
        'player2': 'demo_friend',
        'deckTitle': deck.title,
        'subject': deck.subject,
        'score1': 0,
        'score2': 0,
        'currentQuestionIndex': 0,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        DuelGameScreen.routeName,
        arguments: {
          'duelId': duelDoc.id,
          'deck': deck,
        },
      );
    } catch (e) {
      setState(() {
        error = 'Failed to create duel. Check Firestore rules.';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deck = ModalRoute.of(context)?.settings.arguments as DemoSubject?;
    final selectedDeck = deck ?? demoSubjects.first;

    const Color accentColor = Color(0xFFFF006E);
    const Color purpleColor = Color(0xFF8338EC);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Duel Lobby'),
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
                  Icons.bolt,
                  color: Colors.white,
                  size: 46,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Ready for Duel?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Answer questions, beat your friend, and increase your score in real time.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    _LobbyStatBox(
                      value: '${selectedDeck.cards.length}',
                      label: 'Cards',
                    ),
                    const SizedBox(width: 12),
                    const _LobbyStatBox(
                      value: 'Live',
                      label: 'Sync',
                    ),
                    const SizedBox(width: 12),
                    const _LobbyStatBox(
                      value: 'PvP',
                      label: 'Mode',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Selected Deck',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              leading: CircleAvatar(
                backgroundColor: accentColor.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.style_outlined,
                  color: accentColor,
                ),
              ),
              title: Text(
                selectedDeck.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
              subtitle: Text(
                '${selectedDeck.subject} • ${selectedDeck.cards.length} questions',
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Opponent',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              leading: CircleAvatar(
                backgroundColor: purpleColor.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.person_outline,
                  color: purpleColor,
                ),
              ),
              title: const Text(
                'Demo Friend',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
              subtitle: const Text(
                'Firestore real-time duel opponent',
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Online',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline),
                      SizedBox(width: 10),
                      Text(
                        'How it works',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14),
                  _RuleItem(text: 'Choose the correct answer from options.'),
                  _RuleItem(text: 'Score updates instantly in Firestore.'),
                  _RuleItem(
                      text: 'At the end, you see correct and wrong answers.'),
                ],
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (loading)
            const Center(
              child: CircularProgressIndicator(),
            )
          else
            FilledButton.icon(
              onPressed: () => createDuel(selectedDeck),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start real-time duel'),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _LobbyStatBox extends StatelessWidget {
  final String value;
  final String label;

  const _LobbyStatBox({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleItem extends StatelessWidget {
  final String text;

  const _RuleItem({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 20,
            color: Color(0xFFFF006E),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text),
          ),
        ],
      ),
    );
  }
}
