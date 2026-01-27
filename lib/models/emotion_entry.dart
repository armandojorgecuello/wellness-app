import 'package:cloud_firestore/cloud_firestore.dart';

class EmotionEntry {
  final String? id;
  final DateTime date;
  final double moodLevel;
  final List<String> emotions;
  final String notes;
  
  EmotionEntry({
    this.id,
    required this.date,
    required this.moodLevel,
    required this.emotions,
    this.notes = '',
  });
  
  factory EmotionEntry.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return EmotionEntry(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      moodLevel: (data['mood'] ?? 5.0).toDouble(),
      emotions: List<String>.from(data['emotions'] ?? []),
      notes: data['notes'] ?? '',
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'mood': moodLevel,
      'emotions': emotions,
      'notes': notes,
    };
  }
}
