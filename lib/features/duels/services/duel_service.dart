import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/duel_model.dart';

class DuelService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> createDuel({
    required String player1,
    required String player2,
    required String deckId,
  }) async {
    final doc = await _db.collection('duels').add({
      'player1': player1,
      'player2': player2,
      'deckId': deckId,
      'score1': 0,
      'score2': 0,
      'status': 'waiting',
      'createdAt': Timestamp.now(),
    });

    return doc.id;
  }

  Stream<Duel> watchDuel(String duelId) {
    return _db
        .collection('duels')
        .doc(duelId)
        .snapshots()
        .map((doc) => Duel.fromDoc(doc));
  }

  Future<void> startDuel(String duelId) {
    return _db.collection('duels').doc(duelId).update({'status': 'active'});
  }

  Future<void> incrementScore({
    required String duelId,
    required bool isPlayer1,
  }) {
    final field = isPlayer1 ? 'score1' : 'score2';
    return _db.collection('duels').doc(duelId).update({
      field: FieldValue.increment(1),
    });
  }

  Future<void> finishDuel(String duelId) {
    return _db.collection('duels').doc(duelId).update({'status': 'finished'});
  }
}
