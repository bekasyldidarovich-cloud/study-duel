import 'package:cloud_firestore/cloud_firestore.dart';

class Deck {
  final String id;
  final String title;
  final String subject;
  final String ownerId;
  final String imageUrl;
  final DateTime createdAt;

  Deck({
    required this.id,
    required this.title,
    required this.subject,
    required this.ownerId,
    this.imageUrl = '',
    required this.createdAt,
  });

  factory Deck.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Deck(
      id: doc.id,
      title: data['title'] ?? '',
      subject: data['subject'] ?? '',
      ownerId: data['ownerId'] ?? '',
      imageUrl: data['imageURL'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'ownerId': ownerId,
      'imageURL': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
