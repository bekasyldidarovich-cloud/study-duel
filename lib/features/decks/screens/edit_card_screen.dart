import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditCardScreen extends StatefulWidget {
  static const routeName = '/edit-card';
  const EditCardScreen({super.key});

  @override
  State<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends State<EditCardScreen> {
  final questionController = TextEditingController();
  final answerController = TextEditingController();

  bool loading = false;
  String? error;
  bool initialized = false;

  @override
  void dispose() {
    questionController.dispose();
    answerController.dispose();
    super.dispose();
  }

  Future<void> updateCard({
    required String deckId,
    required String cardId,
  }) async {
    final question = questionController.text.trim();
    final answer = answerController.text.trim();

    if (question.isEmpty || answer.isEmpty) {
      setState(() {
        error = 'Please fill in question and answer.';
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await FirebaseFirestore.instance
          .collection('decks')
          .doc(deckId)
          .collection('cards')
          .doc(cardId)
          .update({
        'question': question,
        'answer': answer,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        error = 'Failed to update card. Check Firestore rules.';
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is! Map) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Card')),
        body: const Center(
          child: Text('No card selected.'),
        ),
      );
    }

    final deckId = args['deckId'] as String?;
    final cardId = args['cardId'] as String?;
    final question = args['question'] as String? ?? '';
    final answer = args['answer'] as String? ?? '';

    if (deckId == null || cardId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Card')),
        body: const Center(
          child: Text('Invalid card data.'),
        ),
      );
    }

    if (!initialized) {
      questionController.text = question;
      answerController.text = answer;
      initialized = true;
    }

    const Color accentColor = Color(0xFFFF006E);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Card'),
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                  size: 46,
                ),
                SizedBox(height: 18),
                Text(
                  'Edit Card',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Update the question and correct answer for this flashcard.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Card content',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Changes will update instantly in Firestore.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: questionController,
                    minLines: 2,
                    maxLines: 4,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Question',
                      prefixIcon: Icon(Icons.help_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: answerController,
                    minLines: 2,
                    maxLines: 4,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Correct answer',
                      prefixIcon: Icon(Icons.check_circle_outline),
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
                  const SizedBox(height: 22),
                  if (loading)
                    const Center(child: CircularProgressIndicator())
                  else
                    FilledButton.icon(
                      onPressed: () {
                        updateCard(
                          deckId: deckId,
                          cardId: cardId,
                        );
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Update card'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Card(
            child: ListTile(
              leading: Icon(Icons.sync),
              title: Text(
                'Firestore update',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: Text(
                'After saving, the card changes will appear automatically in the deck.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
