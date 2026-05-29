import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/demo_subjects.dart';
import 'create_deck_screen.dart';
import 'deck_detail_screen.dart';

class MyDecksScreen extends StatelessWidget {
  static const routeName = '/decks';
  const MyDecksScreen({super.key});

  DemoSubject deckFromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return DemoSubject(
      id: id,
      title: data['title'] ?? 'Untitled Deck',
      subject: data['subject'] ?? 'Unknown',
      cards: const [],
    );
  }

  void openDeck(BuildContext context, DemoSubject deck) {
    Navigator.pushNamed(
      context,
      DeckDetailScreen.routeName,
      arguments: deck,
    );
  }

  void openCreateDeck(BuildContext context) {
    Navigator.pushNamed(
      context,
      CreateDeckScreen.routeName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    const Color accentColor = Color(0xFFFF006E);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Decks')),
        body: const Center(
          child: Text('Please login first.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Decks'),
        actions: [
          IconButton(
            onPressed: () => openCreateDeck(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('decks')
            .where('ownerId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load decks.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final firebaseDocs = [...(snapshot.data?.docs ?? [])];

          firebaseDocs.sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];

            if (aTime is Timestamp && bTime is Timestamp) {
              return bTime.compareTo(aTime);
            }

            return 0;
          });

          final totalDecks = demoSubjects.length + firebaseDocs.length;
          final totalDemoQuestions = demoSubjects.fold<int>(
            0,
            (total, deck) => total + deck.cards.length,
          );

          return ListView(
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
                      Icons.style,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your Study Decks',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Choose a subject, practice flashcards, or start a real-time duel.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        _HeroStat(
                          value: '$totalDecks',
                          label: 'Decks',
                        ),
                        const SizedBox(width: 12),
                        _HeroStat(
                          value: '$totalDemoQuestions',
                          label: 'Questions',
                        ),
                        const SizedBox(width: 12),
                        _HeroStat(
                          value: '${firebaseDocs.length}',
                          label: 'Firebase',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => openCreateDeck(context),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Create new deck'),
              ),
              const SizedBox(height: 24),
              const _SectionHeader(
                title: 'Demo Subjects',
                subtitle: 'Ready-made decks for testing study mode and duels.',
              ),
              const SizedBox(height: 12),
              for (final deck in demoSubjects)
                _DeckCard(
                  icon: Icons.school_outlined,
                  iconColor: accentColor,
                  title: deck.title,
                  subtitle: deck.subject,
                  badge: '${deck.cards.length} questions',
                  onTap: () => openDeck(context, deck),
                ),
              const SizedBox(height: 24),
              const _SectionHeader(
                title: 'My Firebase Decks',
                subtitle: 'Decks saved in Firestore under your account.',
              ),
              const SizedBox(height: 12),
              if (firebaseDocs.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: accentColor.withValues(alpha: 0.12),
                          child: const Icon(
                            Icons.cloud_outlined,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No Firebase decks yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap the button above to create your first custom deck.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              for (final doc in firebaseDocs)
                _DeckCard(
                  icon: Icons.cloud_done_outlined,
                  iconColor: const Color(0xFF8338EC),
                  title: doc.data()['title'] ?? 'Untitled Deck',
                  subtitle: doc.data()['subject'] ?? 'Unknown',
                  badge: 'Saved',
                  onTap: () {
                    final deck = deckFromFirestore(
                      doc.id,
                      doc.data(),
                    );

                    openDeck(context, deck);
                  },
                ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStat({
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
                fontSize: 22,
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}

class _DeckCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String badge;
  final VoidCallback onTap;

  const _DeckCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: iconColor.withValues(alpha: 0.12),
          child: Icon(
            icon,
            color: iconColor,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
