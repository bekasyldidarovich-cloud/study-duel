import 'package:cloud_firestore/cloud_firestore.dart';

class Duel {
  final String id;
  final String player1;
  final String player2;
  final String deckId;
  final int score1;
  final int score2;
  final String status;

  Duel({
    required this.id,
    required this.player1,
    required this.player2,
    required this.deckId,
    this.score1 = 0,
    this.score2 = 0,
    this.status = 'waiting',
  });

  factory Duel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Duel(
      id: doc.id,
      player1: data['player1'] ?? '',
      player2: data['player2'] ?? '',
      deckId: data['deckId'] ?? '',
      score1: data['score1'] ?? 0,
      score2: data['score2'] ?? 0,
      status: data['status'] ?? 'waiting',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'player1': player1,
      'player2': player2,
      'deckId': deckId,
      'score1': score1,
      'score2': score2,
      'status': status,
    };
  }
}
