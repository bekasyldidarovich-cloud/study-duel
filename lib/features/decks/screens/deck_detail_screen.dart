import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/demo_subjects.dart';
import '../../duels/screens/duel_lobby_screen.dart';
import 'add_card_screen.dart';
import 'edit_card_screen.dart';
import 'study_mode_screen.dart';

class DeckDetailScreen extends StatelessWidget {
  static const routeName = '/deck-detail';
  const DeckDetailScreen({super.key});

  Future<bool> confirmDelete(BuildContext context, String title) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete?'),
          content: Text('Are you sure you want to delete "$title"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> deleteDeck(BuildContext context, DemoSubject deck) async {
    if (deck.id == null) return;

    final confirmed = await confirmDelete(context, deck.title);
    if (!confirmed) return;

    final deckRef = FirebaseFirestore.instance.collection('decks').doc(deck.id);

    final cardsSnapshot = await deckRef.collection('cards').get();

    for (final card in cardsSnapshot.docs) {
      await card.reference.delete();
    }

    await deckRef.delete();

    if (!context.mounted) return;
    Navigator.pop(context);
  }

  Future<void> deleteCard({
    required String deckId,
    required String cardId,
  }) async {
    await FirebaseFirestore.instance
        .collection('decks')
        .doc(deckId)
        .collection('cards')
        .doc(cardId)
        .delete();
  }

  DemoCard cardFromData(Map<String, dynamic> data) {
    return DemoCard(
      question: data['question'] ?? '',
      answer: data['answer'] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final deck = ModalRoute.of(context)?.settings.arguments as DemoSubject?;
    final selectedDeck = deck ?? demoSubjects.first;

    if (selectedDeck.id == null) {
      return _DemoDeckDetailContent(deck: selectedDeck);
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('decks')
          .doc(selectedDeck.id)
          .collection('cards')
          .orderBy('createdAt', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(selectedDeck.title)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load cards.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text(selectedDeck.title)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        final cards = docs.map((doc) => cardFromData(doc.data())).toList();

        final firebaseDeck = DemoSubject(
          id: selectedDeck.id,
          title: selectedDeck.title,
          subject: selectedDeck.subject,
          cards: cards,
        );

        return _FirebaseDeckDetailContent(
          deck: firebaseDeck,
          docs: docs,
          onDeleteDeck: () => deleteDeck(context, firebaseDeck),
          onDeleteCard: deleteCard,
          confirmDelete: confirmDelete,
        );
      },
    );
  }
}

class _FirebaseDeckDetailContent extends StatelessWidget {
  final DemoSubject deck;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
  final VoidCallback onDeleteDeck;
  final Future<void> Function({
    required String deckId,
    required String cardId,
  }) onDeleteCard;
  final Future<bool> Function(BuildContext context, String title) confirmDelete;

  const _FirebaseDeckDetailContent({
    required this.deck,
    required this.docs,
    required this.onDeleteDeck,
    required this.onDeleteCard,
    required this.confirmDelete,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);
    const Color purpleColor = Color(0xFF8338EC);

    return Scaffold(
      appBar: AppBar(
        title: Text(deck.title),
        actions: [
          IconButton(
            onPressed: onDeleteDeck,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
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
                  Icons.cloud_done_outlined,
                  color: Colors.white,
                  size: 42,
                ),
                const SizedBox(height: 16),
                Text(
                  deck.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  deck.subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _HeroInfoBox(
                      value: '${deck.cards.length}',
                      label: 'Cards',
                    ),
                    const SizedBox(width: 12),
                    const _HeroInfoBox(
                      value: 'Live',
                      label: 'Firestore',
                    ),
                    const SizedBox(width: 12),
                    const _HeroInfoBox(
                      value: 'PvP',
                      label: 'Duel',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: deck.cards.isEmpty
                      ? null
                      : () {
                          Navigator.pushNamed(
                            context,
                            StudyModeScreen.routeName,
                            arguments: deck,
                          );
                        },
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Study'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: deck.cards.isEmpty
                      ? null
                      : () {
                          Navigator.pushNamed(
                            context,
                            DuelLobbyScreen.routeName,
                            arguments: deck,
                          );
                        },
                  icon: const Icon(Icons.bolt_outlined),
                  label: const Text('Duel'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Questions',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Edit, delete, or add new cards to this deck.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 14),
          if (docs.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: accentColor.withValues(alpha: 0.12),
                      child: const Icon(
                        Icons.add_card_outlined,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'No cards yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap + to add your first question.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
          for (int i = 0; i < docs.length; i++)
            _QuestionCard(
              number: i + 1,
              question: docs[i].data()['question'] ?? '',
              answer: docs[i].data()['answer'] ?? '',
              imageUrl: docs[i].data()['imageURL'] ?? '',
              onEdit: () {
                Navigator.pushNamed(
                  context,
                  EditCardScreen.routeName,
                  arguments: {
                    'deckId': deck.id!,
                    'cardId': docs[i].id,
                    'question': docs[i].data()['question'] ?? '',
                    'answer': docs[i].data()['answer'] ?? '',
                  },
                );
              },
              onDelete: () async {
                final confirmed = await confirmDelete(
                  context,
                  docs[i].data()['question'] ?? 'this card',
                );

                if (!confirmed) return;

                await onDeleteCard(
                  deckId: deck.id!,
                  cardId: docs[i].id,
                );
              },
            ),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(
            context,
            AddCardScreen.routeName,
            arguments: deck,
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add card'),
        backgroundColor: purpleColor,
      ),
    );
  }
}

class _DemoDeckDetailContent extends StatelessWidget {
  final DemoSubject deck;

  const _DemoDeckDetailContent({
    required this.deck,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);

    return Scaffold(
      appBar: AppBar(
        title: Text(deck.title),
      ),
      body: ListView(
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
                  Icons.school_outlined,
                  color: Colors.white,
                  size: 42,
                ),
                const SizedBox(height: 16),
                Text(
                  deck.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  deck.subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _HeroInfoBox(
                      value: '${deck.cards.length}',
                      label: 'Cards',
                    ),
                    const SizedBox(width: 12),
                    const _HeroInfoBox(
                      value: 'Demo',
                      label: 'Deck',
                    ),
                    const SizedBox(width: 12),
                    const _HeroInfoBox(
                      value: 'PvP',
                      label: 'Ready',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: deck.cards.isEmpty
                      ? null
                      : () {
                          Navigator.pushNamed(
                            context,
                            StudyModeScreen.routeName,
                            arguments: deck,
                          );
                        },
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Study'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: deck.cards.isEmpty
                      ? null
                      : () {
                          Navigator.pushNamed(
                            context,
                            DuelLobbyScreen.routeName,
                            arguments: deck,
                          );
                        },
                  icon: const Icon(Icons.bolt_outlined),
                  label: const Text('Duel'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Questions',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < deck.cards.length; i++)
            _QuestionCard(
              number: i + 1,
              question: deck.cards[i].question,
              answer: deck.cards[i].answer,
              imageUrl: '',
              onEdit: null,
              onDelete: null,
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _HeroInfoBox extends StatelessWidget {
  final String value;
  final String label;

  const _HeroInfoBox({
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
                fontSize: 20,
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

class _QuestionCard extends StatelessWidget {
  final int number;
  final String question;
  final String answer;
  final String imageUrl;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _QuestionCard({
    required this.number,
    required this.question,
    required this.answer,
    required this.imageUrl,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  imageUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            if (imageUrl.isNotEmpty) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: accentColor.withValues(alpha: 0.12),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Question',
                        style: TextStyle(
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
                      const Text(
                        'Answer',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        answer,
                        style: const TextStyle(
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onEdit != null || onDelete != null)
                  Column(
                    children: [
                      if (onEdit != null)
                        IconButton(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      if (onDelete != null)
                        IconButton(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline),
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
