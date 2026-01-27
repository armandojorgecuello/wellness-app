import 'package:cloud_firestore/cloud_firestore.dart';
import 'exercise.dart';

enum RoutineType {
  breathing,
  meditation,
  exercise,
  stressManagement,
}

extension RoutineTypeExtension on RoutineType {
  String get value {
    switch (this) {
      case RoutineType.breathing:
        return 'breathing';
      case RoutineType.meditation:
        return 'meditation';
      case RoutineType.exercise:
        return 'exercise';
      case RoutineType.stressManagement:
        return 'stress_management';
    }
  }

  static RoutineType fromString(String value) {
    switch (value) {
      case 'breathing':
        return RoutineType.breathing;
      case 'meditation':
        return RoutineType.meditation;
      case 'exercise':
        return RoutineType.exercise;
      case 'stress_management':
        return RoutineType.stressManagement;
      default:
        return RoutineType.breathing;
    }
  }
}

class Routine {
  final String? id;
  final String title;
  final String description;
  final RoutineType type;
  final String? imageUrl;
  final int durationMinutes;
  final int difficulty; // 1-5
  final List<Exercise> exercises;
  final List<String> benefits;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Routine({
    this.id,
    required this.title,
    required this.description,
    required this.type,
    this.imageUrl,
    required this.durationMinutes,
    this.difficulty = 1,
    required this.exercises,
    this.benefits = const [],
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory Routine.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Routine(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: RoutineTypeExtension.fromString(data['type'] ?? 'breathing'),
      imageUrl: data['image_url'],
      durationMinutes: data['duration_minutes'] ?? 5,
      difficulty: data['difficulty'] ?? 1,
      exercises: (data['exercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      benefits: List<String>.from(data['benefits'] ?? []),
      isActive: data['is_active'] ?? true,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type.value,
      'image_url': imageUrl,
      'duration_minutes': durationMinutes,
      'difficulty': difficulty,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'benefits': benefits,
      'is_active': isActive,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  Routine copyWith({
    String? id,
    String? title,
    String? description,
    RoutineType? type,
    String? imageUrl,
    int? durationMinutes,
    int? difficulty,
    List<Exercise>? exercises,
    List<String>? benefits,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Routine(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      difficulty: difficulty ?? this.difficulty,
      exercises: exercises ?? this.exercises,
      benefits: benefits ?? this.benefits,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
