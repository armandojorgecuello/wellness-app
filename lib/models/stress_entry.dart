import 'package:cloud_firestore/cloud_firestore.dart';

class StressEntry {
  final String? id;
  final DateTime date;
  final double level;
  final List<String> triggers;
  
  StressEntry({
    this.id,
    required this.date,
    required this.level,
    required this.triggers,
  });
  
  factory StressEntry.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return StressEntry(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      level: (data['level'] ?? 5.0).toDouble(),
      triggers: List<String>.from(data['triggers'] ?? []),
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'level': level,
      'triggers': triggers,
    };
  }
}
