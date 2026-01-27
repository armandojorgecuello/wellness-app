import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/routine.dart';
import '../models/exercise.dart';
import '../models/routine_completion.dart';
import 'firestore_service.dart';
import 'cloud_functions_service.dart';

class RoutinesService {
  final FirestoreService _firestoreService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CloudFunctionsService? _cloudFunctions;

  RoutinesService(this._firestoreService, {CloudFunctionsService? cloudFunctions})
      : _cloudFunctions = cloudFunctions;

  // Get default/predefined routines - Técnicas reales y probadas
  List<Routine> getDefaultRoutines() {
    return [
      // Técnica 4-7-8 de Dr. Andrew Weil (técnica real y probada)
      Routine(
        title: 'Respiración 4-7-8 (Dr. Weil)',
        description: 'Técnica desarrollada por el Dr. Andrew Weil para inducir la relajación. Ideal para conciliar el sueño y reducir la ansiedad.',
        type: RoutineType.breathing,
        durationMinutes: 5,
        difficulty: 1,
        benefits: [
          'Reduce el estrés y la ansiedad',
          'Ayuda a conciliar el sueño',
          'Calma el sistema nervioso',
          'Mejora la concentración'
        ],
        createdAt: DateTime.now(),
        exercises: [
          Exercise(
            id: 'prep_1',
            title: 'Preparación',
            description: 'Coloca la punta de la lengua contra el tejido detrás de los dientes superiores',
            type: ExerciseType.instruction,
            durationSeconds: 15,
            order: 0,
            instructions: [
              'Siéntate cómodamente con la espalda recta',
              'Coloca la punta de la lengua en el paladar',
              'Exhala completamente por la boca',
            ],
          ),
          Exercise(
            id: 'cycle_1',
            title: 'Ciclo 4-7-8',
            description: 'Repite este ciclo 4 veces: Inhala 4, mantén 7, exhala 8',
            type: ExerciseType.breathing,
            durationSeconds: 76, // 4 ciclos de 19 segundos cada uno (4+7+8)
            order: 1,
            config: {
              'breathing_in': 4,
              'hold': 7,
              'breathing_out': 8,
              'cycles': 4,
            },
            instructions: [
              'Inhala por la nariz contando hasta 4',
              'Mantén la respiración contando hasta 7',
              'Exhala por la boca contando hasta 8',
            ],
          ),
        ],
      ),
      
      // Box Breathing - Técnica usada por Navy SEALs (técnica real)
      Routine(
        title: 'Box Breathing (Navy SEALs)',
        description: 'Técnica de respiración cuadrada usada por Navy SEALs para mantener la calma bajo presión. 4 segundos en cada fase.',
        type: RoutineType.breathing,
        durationMinutes: 4,
        difficulty: 1,
        benefits: [
          'Mejora el enfoque y concentración',
          'Reduce la ansiedad',
          'Equilibra el sistema nervioso',
          'Aumenta la claridad mental'
        ],
        createdAt: DateTime.now(),
        exercises: [
          Exercise(
            id: 'prep_2',
            title: 'Preparación',
            description: 'Siéntate cómodamente con la espalda recta',
            type: ExerciseType.instruction,
            durationSeconds: 10,
            order: 0,
            instructions: [
              'Siéntate cómodamente',
              'Espalda recta pero relajada',
              'Cierra los ojos suavemente',
            ],
          ),
          Exercise(
            id: 'box_cycle',
            title: 'Ciclo de Respiración en Caja',
            description: 'Repite el ciclo: Inhala 4, mantén 4, exhala 4, mantén 4. Repite 5 veces.',
            type: ExerciseType.breathing,
            durationSeconds: 80, // 5 ciclos de 16 segundos (4+4+4+4)
            order: 1,
            config: {
              'breathing_in': 4,
              'hold': 4,
              'breathing_out': 4,
              'hold_after_exhale': 4,
              'cycles': 5,
            },
            instructions: [
              'Inhala por la nariz contando hasta 4',
              'Mantén la respiración contando hasta 4',
              'Exhala por la nariz contando hasta 4',
              'Mantén sin aire contando hasta 4',
            ],
          ),
        ],
      ),
      
      // Respiración Diafragmática - Técnica médica real
      Routine(
        title: 'Respiración Diafragmática',
        description: 'Técnica de respiración profunda recomendada por profesionales de la salud para reducir el estrés y mejorar la oxigenación.',
        type: RoutineType.breathing,
        durationMinutes: 6,
        difficulty: 2,
        benefits: [
          'Mejora la oxigenación del cuerpo',
          'Reduce la tensión muscular',
          'Activa el sistema de relajación',
          'Mejora la función pulmonar'
        ],
        createdAt: DateTime.now(),
        exercises: [
          Exercise(
            id: 'prep_3',
            title: 'Preparación',
            description: 'Coloca una mano en el pecho y otra en el abdomen',
            type: ExerciseType.instruction,
            durationSeconds: 20,
            order: 0,
            instructions: [
              'Acuéstate o siéntate cómodamente',
              'Coloca una mano en el pecho, otra en el abdomen',
              'La mano del abdomen debe moverse más que la del pecho',
            ],
          ),
          Exercise(
            id: 'diaphragmatic_cycle',
            title: 'Respiración Profunda',
            description: 'Inhala profundamente por la nariz (5 seg), exhala lentamente por la boca (6 seg). Repite 8 veces.',
            type: ExerciseType.breathing,
            durationSeconds: 88, // 8 ciclos de 11 segundos (5+6)
            order: 1,
            config: {
              'breathing_in': 5,
              'breathing_out': 6,
              'cycles': 8,
            },
            instructions: [
              'Inhala profundamente por la nariz (5 segundos)',
              'Siente cómo se expande el abdomen',
              'Exhala lentamente por la boca (6 segundos)',
              'Siente cómo se contrae el abdomen',
            ],
          ),
        ],
      ),
      
      // Meditación Mindfulness - Técnica real basada en MBSR
      Routine(
        title: 'Meditación Mindfulness (5 min)',
        description: 'Meditación de atención plena basada en el programa MBSR (Mindfulness-Based Stress Reduction) desarrollado por Jon Kabat-Zinn.',
        type: RoutineType.meditation,
        durationMinutes: 5,
        difficulty: 2,
        benefits: [
          'Reduce el estrés y la ansiedad',
          'Mejora la concentración',
          'Promueve la claridad mental',
          'Desarrolla la atención plena'
        ],
        createdAt: DateTime.now(),
        exercises: [
          Exercise(
            id: 'med_prep',
            title: 'Preparación',
            type: ExerciseType.instruction,
            durationSeconds: 30,
            order: 0,
            instructions: [
              'Encuentra un lugar tranquilo',
              'Siéntate cómodamente con la espalda recta',
              'Cierra los ojos suavemente',
              'Toma 3 respiraciones profundas',
            ],
          ),
          Exercise(
            id: 'med_breath',
            title: 'Atención a la Respiración',
            type: ExerciseType.meditation,
            durationSeconds: 90,
            order: 1,
            instructions: [
              'Lleva tu atención a la respiración natural',
              'Observa cómo entra y sale el aire',
              'No intentes controlarla, solo observa',
              'Si tu mente divaga, vuelve suavemente a la respiración',
            ],
          ),
          Exercise(
            id: 'med_body',
            title: 'Escaneo Corporal',
            type: ExerciseType.meditation,
            durationSeconds: 120,
            order: 2,
            instructions: [
              'Lleva tu atención a los dedos de los pies',
              'Observa las sensaciones sin juzgar',
              'Mueve la atención lentamente por todo el cuerpo',
              'Desde los pies hasta la cabeza',
            ],
          ),
          Exercise(
            id: 'med_present',
            title: 'Presencia Plena',
            type: ExerciseType.meditation,
            durationSeconds: 60,
            order: 3,
            instructions: [
              'Mantén la atención en el momento presente',
              'Observa los sonidos, sensaciones, pensamientos',
              'No te apegues a nada, solo observa',
              'Sé amable contigo mismo',
            ],
          ),
          Exercise(
            id: 'med_close',
            title: 'Finalización',
            type: ExerciseType.instruction,
            durationSeconds: 30,
            order: 4,
            instructions: [
              'Lentamente abre los ojos',
              'Mueve suavemente los dedos de manos y pies',
              'Toma conciencia de tu entorno',
              'Lleva esta calma contigo',
            ],
          ),
        ],
      ),
      
      // Estiramientos Matutinos - Rutina real de yoga/estiramiento
      Routine(
        title: 'Estiramientos Matutinos',
        description: 'Rutina de estiramientos suaves basada en yoga y movilidad articular para comenzar el día con energía y flexibilidad.',
        type: RoutineType.exercise,
        durationMinutes: 8,
        difficulty: 1,
        benefits: [
          'Mejora la flexibilidad',
          'Reduce la rigidez matutina',
          'Aumenta la circulación',
          'Prepara el cuerpo para el día'
        ],
        createdAt: DateTime.now(),
        exercises: [
          Exercise(
            id: 'stretch_warmup',
            title: 'Calentamiento',
            type: ExerciseType.instruction,
            durationSeconds: 20,
            order: 0,
            instructions: [
              'Párate con los pies separados al ancho de los hombros',
              'Mueve los brazos en círculos pequeños',
              'Gira suavemente el cuello',
            ],
          ),
          Exercise(
            id: 'stretch_neck',
            title: 'Estiramiento de Cuello',
            type: ExerciseType.movement,
            durationSeconds: 40,
            order: 1,
            instructions: [
              'Inclina la cabeza suavemente hacia la derecha',
              'Mantén 15 segundos',
              'Vuelve al centro',
              'Repite hacia la izquierda',
            ],
          ),
          Exercise(
            id: 'stretch_shoulders',
            title: 'Estiramiento de Hombros',
            type: ExerciseType.movement,
            durationSeconds: 40,
            order: 2,
            instructions: [
              'Lleva el brazo derecho sobre el pecho',
              'Sujétalo con el brazo izquierdo',
              'Mantén 20 segundos',
              'Repite con el otro brazo',
            ],
          ),
          Exercise(
            id: 'stretch_back',
            title: 'Estiramiento de Espalda',
            type: ExerciseType.movement,
            durationSeconds: 60,
            order: 3,
            instructions: [
              'Siéntate con las piernas extendidas',
              'Inclínate hacia adelante lentamente',
              'Alcanza hacia los dedos de los pies',
              'Mantén 30 segundos, respira profundamente',
            ],
          ),
          Exercise(
            id: 'stretch_legs',
            title: 'Estiramiento de Piernas',
            type: ExerciseType.movement,
            durationSeconds: 60,
            order: 4,
            instructions: [
              'Estira la pierna derecha',
              'Flexiona el pie hacia ti',
              'Mantén 20 segundos',
              'Repite con la pierna izquierda',
            ],
          ),
          Exercise(
            id: 'stretch_final',
            title: 'Relajación Final',
            type: ExerciseType.rest,
            durationSeconds: 30,
            order: 5,
            instructions: [
              'Respira profundamente 3 veces',
              'Siente la relajación en todo el cuerpo',
              'Preparado para comenzar el día',
            ],
          ),
        ],
      ),
      
      // Relajación Muscular Progresiva - Técnica de Jacobson (técnica real)
      Routine(
        title: 'Relajación Muscular Progresiva',
        description: 'Técnica desarrollada por el Dr. Edmund Jacobson para reducir la tensión muscular y el estrés mediante la tensión y relajación de grupos musculares.',
        type: RoutineType.stressManagement,
        durationMinutes: 10,
        difficulty: 2,
        benefits: [
          'Reduce la tensión muscular',
          'Disminuye el estrés y la ansiedad',
          'Mejora la calidad del sueño',
          'Aumenta la conciencia corporal'
        ],
        createdAt: DateTime.now(),
        exercises: [
          Exercise(
            id: 'pmr_prep',
            title: 'Preparación',
            type: ExerciseType.instruction,
            durationSeconds: 30,
            order: 0,
            instructions: [
              'Acuéstate o siéntate cómodamente',
              'Cierra los ojos',
              'Respira profundamente 3 veces',
              'Toma conciencia de tu cuerpo',
            ],
          ),
          Exercise(
            id: 'pmr_feet',
            title: 'Pies y Piernas',
            type: ExerciseType.movement,
            durationSeconds: 30,
            order: 1,
            instructions: [
              'Tensa los músculos de los pies y pantorrillas',
              'Mantén la tensión 5 segundos',
              'Relaja completamente',
              'Siente la diferencia',
            ],
          ),
          Exercise(
            id: 'pmr_thighs',
            title: 'Muslos',
            type: ExerciseType.movement,
            durationSeconds: 30,
            order: 2,
            instructions: [
              'Tensa los músculos de los muslos',
              'Mantén 5 segundos',
              'Relaja completamente',
            ],
          ),
          Exercise(
            id: 'pmr_abdomen',
            title: 'Abdomen',
            type: ExerciseType.movement,
            durationSeconds: 30,
            order: 3,
            instructions: [
              'Tensa los músculos del abdomen',
              'Mantén 5 segundos',
              'Relaja completamente',
            ],
          ),
          Exercise(
            id: 'pmr_arms',
            title: 'Brazos y Manos',
            type: ExerciseType.movement,
            durationSeconds: 30,
            order: 4,
            instructions: [
              'Aprieta los puños y tensa los brazos',
              'Mantén 5 segundos',
              'Relaja completamente',
            ],
          ),
          Exercise(
            id: 'pmr_shoulders',
            title: 'Hombros y Cuello',
            type: ExerciseType.movement,
            durationSeconds: 30,
            order: 5,
            instructions: [
              'Lleva los hombros hacia las orejas',
              'Tensa el cuello',
              'Mantén 5 segundos',
              'Relaja completamente',
            ],
          ),
          Exercise(
            id: 'pmr_face',
            title: 'Cara',
            type: ExerciseType.movement,
            durationSeconds: 30,
            order: 6,
            instructions: [
              'Arruga la frente',
              'Aprieta los ojos y la boca',
              'Mantén 5 segundos',
              'Relaja completamente',
            ],
          ),
          Exercise(
            id: 'pmr_final',
            title: 'Relajación Completa',
            type: ExerciseType.rest,
            durationSeconds: 120,
            order: 7,
            instructions: [
              'Siente la relajación en todo el cuerpo',
              'Respira profundamente',
              'Disfruta esta sensación de calma',
              'Lentamente abre los ojos cuando estés listo',
            ],
          ),
        ],
      ),
    ];
  }

  // Save routine completion
  Future<void> saveRoutineCompletion(String userId, RoutineCompletion completion) async {
    try {
      await _firestoreService.saveRoutineCompletion(userId, completion);
    } catch (e) {
      rethrow;
    }
  }

  // Get routine completions
  Stream<List<RoutineCompletion>> getRoutineCompletionsStream(
    String userId, {
    int days = 30,
  }) {
    return _firestoreService.getRoutineCompletionsStream(userId, days: days);
  }

  // Get user's favorite routines (most completed)
  Future<List<String>> getFavoriteRoutineIds(String userId, {int limit = 5}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('routine_completions')
          .get();

      final Map<String, int> routineCounts = {};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final routineId = data['routine_id'] as String?;
        if (routineId != null) {
          routineCounts[routineId] = (routineCounts[routineId] ?? 0) + 1;
        }
      }

      final sorted = routineCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sorted.take(limit).map((e) => e.key).toList();
    } catch (e) {
      return [];
    }
  }

  // Generar rutina personalizada usando Cloud Functions
  Future<Routine?> generateCustomRoutine({
    required RoutineType type,
    int? durationMinutes,
    int? difficulty,
    Map<String, dynamic>? userData,
  }) async {
    if (_cloudFunctions == null) {
      return null; // Si no hay Cloud Functions, retornar null y usar rutinas hardcodeadas
    }

    try {
      final typeString = type.value;
      final response = await _cloudFunctions!.generateRoutine(
        type: typeString,
        durationMinutes: durationMinutes,
        difficulty: difficulty,
        userData: userData,
      );

      if (response['error'] != null) {
        return null; // Si hay error, usar rutinas hardcodeadas
      }

      return _parseRoutineFromGemini(response);
    } catch (e) {
      // Si falla, retornar null para usar rutinas hardcodeadas
      return null;
    }
  }

  Routine? _parseRoutineFromGemini(Map<String, dynamic> data) {
    try {
      final exercises = (data['exercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [];

      // Validar que tenga ejercicios
      if (exercises.isEmpty) {
        return null;
      }

      // Validar que el título no sea genérico (indicador de técnica inventada)
      final title = data['title'] ?? '';
      if (title.isEmpty || title.toLowerCase().contains('personalizada') || 
          title.toLowerCase().contains('custom')) {
        return null;
      }

      return Routine(
        title: title,
        description: data['description'] ?? '',
        type: RoutineTypeExtension.fromString(data['type'] ?? 'breathing'),
        durationMinutes: data['duration_minutes'] ?? 5,
        difficulty: data['difficulty'] ?? 1,
        benefits: List<String>.from(data['benefits'] ?? []),
        exercises: exercises,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  // Obtener rutinas: usar Cloud Functions para generar rutinas reales, con fallback a hardcodeadas
  Future<List<Routine>> getRoutines({
    RoutineType? filterType,
    Map<String, dynamic>? userData,
    bool useGemini = true, // Mantener nombre para compatibilidad
  }) async {
    // Si se solicita usar Cloud Functions y está disponible
    if (useGemini && _cloudFunctions != null) {
      try {
        final routines = <Routine>[];
        
        // Generar rutinas para cada tipo si no hay filtro, o solo el tipo solicitado
        final typesToGenerate = filterType != null 
            ? [filterType] 
            : [RoutineType.breathing, RoutineType.meditation, RoutineType.exercise, RoutineType.stressManagement];
        
        for (final type in typesToGenerate) {
          try {
            final customRoutine = await generateCustomRoutine(
              type: type,
              userData: userData,
            );
            
            if (customRoutine != null) {
              routines.add(customRoutine);
            }
          } catch (e) {
            // Si falla generar una rutina, continuar con las demás
            continue;
          }
        }
        
        // Si se generaron rutinas exitosamente, retornarlas
        if (routines.isNotEmpty) {
          return routines;
        }
      } catch (e) {
        // Si falla completamente, usar rutinas hardcodeadas
      }
    }
    
    // Fallback: usar rutinas hardcodeadas (técnicas reales y probadas)
    final routines = getDefaultRoutines();

    // Si hay filtro de tipo, aplicar
    if (filterType != null) {
      return routines.where((r) => r.type == filterType).toList();
    }

    return routines;
  }
}
