import 'package:cloud_firestore/cloud_firestore.dart';

class Notification {
  final String? id;
  final String userId;
  final String type;
  final String? tip;
  final String? title;
  final String? body;
  final DateTime createdAt;
  final bool read;

  Notification({
    this.id,
    required this.userId,
    required this.type,
    this.tip,
    this.title,
    this.body,
    required this.createdAt,
    this.read = false,
  });

  factory Notification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    // Si no hay created_at, usar la fecha de creación del documento o ahora
    DateTime createdAt;
    if (data['created_at'] != null) {
      createdAt = (data['created_at'] as Timestamp).toDate();
    } else if (data['createdAt'] != null) {
      createdAt = (data['createdAt'] as Timestamp).toDate();
    } else {
      // Si el documento tiene timestamp de creación, usarlo; si no, usar ahora
      // Nota: Firestore no expone directamente la fecha de creación del documento
      // así que usamos DateTime.now() como fallback
      createdAt = DateTime.now();
    }
    
    return Notification(
      id: doc.id,
      userId: data['user_id'] ?? '',
      type: data['type'] ?? 'daily_tip',
      tip: data['tip'],
      title: data['title'],
      body: data['body'],
      createdAt: createdAt,
      read: data['read'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'type': type,
      if (tip != null) 'tip': tip,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      'created_at': Timestamp.fromDate(createdAt),
      'read': read,
    };
  }

  Map<String, dynamic> toCacheMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'tip': tip,
      'title': title,
      'body': body,
      'created_at': createdAt.toIso8601String(),
      'read': read,
    };
  }

  factory Notification.fromCacheMap(Map<String, dynamic> map) {
    return Notification(
      id: map['id'],
      userId: map['user_id'] ?? '',
      type: map['type'] ?? 'daily_tip',
      tip: map['tip'],
      title: map['title'],
      body: map['body'],
      createdAt: DateTime.parse(map['created_at']),
      read: map['read'] ?? false,
    );
  }

  Notification copyWith({
    String? id,
    String? userId,
    String? type,
    String? tip,
    String? title,
    String? body,
    DateTime? createdAt,
    bool? read,
  }) {
    return Notification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      tip: tip ?? this.tip,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      read: read ?? this.read,
    );
  }

  bool get isToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }
}
