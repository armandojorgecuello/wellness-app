/// Tipo de objetivo
enum GoalType {
  sleep,      // Dormir X horas
  exercise,   // Hacer ejercicio X veces por semana
  finance,    // Ahorrar X por mes
  mood,       // Mantener ánimo promedio de X
  stress,     // Mantener estrés por debajo de X
  custom,     // Objetivo personalizado
}

/// Frecuencia del objetivo
enum GoalFrequency {
  daily,      // Diario
  weekly,      // Semanal
  monthly,    // Mensual
}

/// Estado del objetivo
enum GoalStatus {
  active,     // Activo
  paused,     // Pausado
  completed,  // Completado
  archived,   // Archivado
}

class GoalEntity {
  final String? id;
  final String userId;
  final String title;
  final String? description;
  final GoalType type;
  final GoalFrequency frequency;
  final GoalStatus status;
  final double targetValue; // Valor objetivo (horas, veces, monto, etc.)
  final String? unit; // Unidad (horas, veces, pesos, etc.)
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? dueDate; // Fecha límite opcional
  final int currentStreak; // Racha actual
  final int longestStreak; // Racha más larga
  final DateTime? lastCompletedDate; // Última fecha completada
  
  const GoalEntity({
    this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.type,
    required this.frequency,
    this.status = GoalStatus.active,
    required this.targetValue,
    this.unit,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletedDate,
  });
  
  GoalEntity copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    GoalType? type,
    GoalFrequency? frequency,
    GoalStatus? status,
    double? targetValue,
    String? unit,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? dueDate,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastCompletedDate,
  }) {
    return GoalEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      status: status ?? this.status,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      dueDate: dueDate ?? this.dueDate,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
    );
  }
}
