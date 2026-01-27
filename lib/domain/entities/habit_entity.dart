/// Tipo de hábito
enum HabitType {
  sleep,      // Dormir
  exercise,   // Ejercicio
  meditation, // Meditación
  reading,    // Lectura
  water,      // Beber agua
  finance,    // Ahorro/gasto
  mood,       // Estado de ánimo
  custom,     // Personalizado
}

class HabitEntity {
  final String? id;
  final String userId;
  final String name;
  final String? description;
  final HabitType type;
  final bool isActive;
  final DateTime createdAt;
  final int currentStreak; // Racha actual
  final int longestStreak; // Racha más larga
  final DateTime? lastCompletedDate; // Última fecha completada
  final List<DateTime> completedDates; // Fechas completadas
  final int? reminderHour; // Hora del recordatorio (0-23)
  final int? reminderMinute; // Minuto del recordatorio (0-59)
  
  const HabitEntity({
    this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.type,
    this.isActive = true,
    required this.createdAt,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletedDate,
    this.completedDates = const [],
    this.reminderHour,
    this.reminderMinute,
  });
  
  HabitEntity copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    HabitType? type,
    bool? isActive,
    DateTime? createdAt,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastCompletedDate,
    List<DateTime>? completedDates,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return HabitEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      completedDates: completedDates ?? this.completedDates,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}
