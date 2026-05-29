import 'package:cloud_firestore/cloud_firestore.dart';

class StudyCard {
  final String id;
  final String question;
  final String answer;
  final String imageUrl;
  final DateTime createdAt;

  StudyCard({
    required this.id,
    required this.question,
    required this.answer,
    this.imageUrl = '',
    required this.createdAt,
  });

  factory StudyCard.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return StudyCard(
      id: doc.id,
      question: data['question'] ?? '',
      answer: data['answer'] ?? '',
      imageUrl: data['imageURL'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'answer': answer,
      'imageURL': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
