enum ExerciseType {
  breathing,
  movement,
  meditation,
  instruction,
  rest,
}

extension ExerciseTypeExtension on ExerciseType {
  String get value {
    switch (this) {
      case ExerciseType.breathing:
        return 'breathing';
      case ExerciseType.movement:
        return 'movement';
      case ExerciseType.meditation:
        return 'meditation';
      case ExerciseType.instruction:
        return 'instruction';
      case ExerciseType.rest:
        return 'rest';
    }
  }

  static ExerciseType fromString(String value) {
    switch (value) {
      case 'breathing':
        return ExerciseType.breathing;
      case 'movement':
        return ExerciseType.movement;
      case 'meditation':
        return ExerciseType.meditation;
      case 'instruction':
        return ExerciseType.instruction;
      case 'rest':
        return ExerciseType.rest;
      default:
        return ExerciseType.instruction;
    }
  }
}

class Exercise {
  final String id;
  final String title;
  final String? description;
  final ExerciseType type;
  final int durationSeconds;
  final Map<String, dynamic>? config; // For breathing patterns, etc.
  final List<String>? instructions;
  final int order;

  Exercise({
    required this.id,
    required this.title,
    this.description,
    required this.type,
    required this.durationSeconds,
    this.config,
    this.instructions,
    required this.order,
  });

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'],
      type: ExerciseTypeExtension.fromString(map['type'] ?? 'instruction'),
      durationSeconds: map['duration_seconds'] ?? 30,
      config: map['config'] != null ? Map<String, dynamic>.from(map['config']) : null,
      instructions: map['instructions'] != null ? List<String>.from(map['instructions']) : null,
      order: map['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.value,
      'duration_seconds': durationSeconds,
      'config': config,
      'instructions': instructions,
      'order': order,
    };
  }

  // Helper for breathing exercises
  int? get breathingInSeconds => config?['breathing_in'] as int?;
  int? get breathingOutSeconds => config?['breathing_out'] as int?;
  int? get holdSeconds => config?['hold'] as int?;
  int? get holdAfterExhaleSeconds => config?['hold_after_exhale'] as int?;
}
