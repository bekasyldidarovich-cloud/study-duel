import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/card_model.dart';
import '../../../models/deck_model.dart';

class DeckService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Deck>> watchUserDecks(String uid) {
    return _db
        .collection('decks')
        .where('ownerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Deck.fromDoc).toList());
  }

  Future<String> createDeck({
    required String title,
    required String subject,
    required String ownerId,
    String imageUrl = '',
  }) async {
    final doc = await _db.collection('decks').add({
      'title': title,
      'subject': subject,
      'ownerId': ownerId,
      'imageURL': imageUrl,
      'createdAt': Timestamp.now(),
    });

    return doc.id;
  }

  Future<void> updateDeck(String deckId, Map<String, dynamic> data) {
    return _db.collection('decks').doc(deckId).update(data);
  }

  Future<void> deleteDeck(String deckId) {
    return _db.collection('decks').doc(deckId).delete();
  }

  Stream<List<StudyCard>> watchCards(String deckId) {
    return _db
        .collection('decks')
        .doc(deckId)
        .collection('cards')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(StudyCard.fromDoc).toList());
  }

  Future<void> addCard({
    required String deckId,
    required String question,
    required String answer,
    String imageUrl = '',
  }) {
    return _db.collection('decks').doc(deckId).collection('cards').add({
      'question': question,
      'answer': answer,
      'imageURL': imageUrl,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> updateCard({
    required String deckId,
    required String cardId,
    required Map<String, dynamic> data,
  }) {
    return _db
        .collection('decks')
        .doc(deckId)
        .collection('cards')
        .doc(cardId)
        .update(data);
  }

  Future<void> deleteCard({
    required String deckId,
    required String cardId,
  }) {
    return _db
        .collection('decks')
        .doc(deckId)
        .collection('cards')
        .doc(cardId)
        .delete();
  }
}
