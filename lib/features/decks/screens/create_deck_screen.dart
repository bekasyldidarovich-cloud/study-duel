import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateDeckScreen extends StatefulWidget {
  static const routeName = '/create-deck';

  const CreateDeckScreen({super.key});

  @override
  State<CreateDeckScreen> createState() => _CreateDeckScreenState();
}

class _CreateDeckScreenState extends State<CreateDeckScreen> {
  final titleController = TextEditingController();
  final subjectController = TextEditingController();

  bool loading = false;
  String? error;

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    super.dispose();
  }

  Future<void> saveDeck() async {
    final title = titleController.text.trim();
    final subject = subjectController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => error = 'Please login first.');
      return;
    }

    if (title.isEmpty || subject.isEmpty) {
      setState(() => error = 'Please fill in deck title and subject.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await FirebaseFirestore.instance.collection('decks').add({
        'title': title,
        'subject': subject,
        'ownerId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => error = 'Failed to create deck. Check Firebase.');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Deck'),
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
                  Icons.add_circle_outline,
                  color: Colors.white,
                  size: 46,
                ),
                SizedBox(height: 18),
                Text(
                  'Create New Deck',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Add your own subject and build custom flashcards for study and duels.',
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
                    'Deck details',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Use a clear title and subject name.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: titleController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Deck title',
                      hintText: 'Example: Physics Basics',
                      prefixIcon: Icon(Icons.style_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: subjectController,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Subject',
                      hintText: 'Example: Physics',
                      prefixIcon: Icon(Icons.school_outlined),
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
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: saveDeck,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save deck'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Card(
            child: ListTile(
              leading: Icon(Icons.tips_and_updates_outlined),
              title: Text(
                'Tip',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: Text(
                'After creating a deck, open it and add at least 5 cards.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
