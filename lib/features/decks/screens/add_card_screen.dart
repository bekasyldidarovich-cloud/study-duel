import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/demo_subjects.dart';
import '../../../core/data/app_data.dart';
import '../../../shared/widgets/app_button.dart';

class AddCardScreen extends StatefulWidget {
  static const routeName = '/add-card';
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final questionController = TextEditingController();
  final answerController = TextEditingController();

  bool loading = false;
  String? error;

  @override
  void dispose() {
    questionController.dispose();
    answerController.dispose();
    super.dispose();
  }

  Future<void> saveCard(DemoSubject deck) async {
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
      if (deck.id != null) {
        await FirebaseFirestore.instance
            .collection('decks')
            .doc(deck.id)
            .collection('cards')
            .add({
          'question': question,
          'answer': answer,
          'imageURL': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        AppData.addCardToSubject(
          subjectTitle: deck.title,
          card: DemoCard(
            question: question,
            answer: answer,
          ),
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        error = 'Failed to save card. Check Firestore rules.';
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

    if (deck == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Add Card')),
        body: const Center(child: Text('No deck selected.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Add Card')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              deck.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: questionController,
              decoration: const InputDecoration(labelText: 'Question'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: answerController,
              decoration: const InputDecoration(labelText: 'Answer'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Add photo'),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 20),
            if (loading)
              const CircularProgressIndicator()
            else
              AppButton(
                label: 'Save card',
                onPressed: () => saveCard(deck),
              ),
          ],
        ),
      ),
    );
  }
}
