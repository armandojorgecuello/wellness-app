import '../models/emotion_entry.dart';
import '../models/health_entry.dart';
import '../models/finance_entry.dart';
import '../models/stress_entry.dart';
import '../services/firestore_service.dart';

/// Generador de datos de prueba para activar alertas
class TestDataGenerator {
  final FirestoreService _firestoreService = FirestoreService();

  /// Genera datos de prueba que activarán alertas de bajo ánimo
  /// Requiere 3+ días consecutivos con ánimo <= 3.0
  Future<void> generateLowMoodData(String userId) async {
    final now = DateTime.now();
    
    // Generar 3 días consecutivos con bajo ánimo
    for (int i = 0; i < 3; i++) {
      final date = now.subtract(Duration(days: i));
      
      await _firestoreService.saveEmotionEntry(
        userId,
        EmotionEntry(
          date: date,
          moodLevel: 2.5, // Bajo ánimo
          emotions: ['triste', 'ansioso'],
          notes: 'Datos de prueba - bajo ánimo',
        ),
      );
      
      await _firestoreService.saveHealthEntry(
        userId,
        HealthEntry(
          date: date,
          sleepHours: 7.0,
          exerciseMinutes: 30,
          meals: ['desayuno', 'almuerzo', 'cena'],
        ),
      );
      
      await _firestoreService.saveStressEntry(
        userId,
        StressEntry(
          date: date,
          level: 5.0,
          triggers: ['trabajo'],
        ),
      );
      
      await _firestoreService.saveFinanceEntry(
        userId,
        FinanceEntry(
          date: date,
          transactions: [
            Transaction(amount: 50.0, category: 'comida'),
          ],
          hadWorry: false,
        ),
      );
    }
    
    print('✅ Datos de bajo ánimo generados (3 días consecutivos)');
  }

  /// Genera datos de prueba que activarán alertas de alto estrés
  /// Requiere 3+ días consecutivos con estrés >= 7.0
  Future<void> generateHighStressData(String userId) async {
    final now = DateTime.now();
    
    // Generar 3 días consecutivos con alto estrés
    for (int i = 0; i < 3; i++) {
      final date = now.subtract(Duration(days: i));
      
      await _firestoreService.saveEmotionEntry(
        userId,
        EmotionEntry(
          date: date,
          moodLevel: 5.0,
          emotions: ['preocupado'],
          notes: 'Datos de prueba - alto estrés',
        ),
      );
      
      await _firestoreService.saveHealthEntry(
        userId,
        HealthEntry(
          date: date,
          sleepHours: 7.0,
          exerciseMinutes: 30,
          meals: ['desayuno', 'almuerzo', 'cena'],
        ),
      );
      
      await _firestoreService.saveStressEntry(
        userId,
        StressEntry(
          date: date,
          level: 8.0, // Alto estrés
          triggers: ['trabajo', 'deadlines'],
        ),
      );
      
      await _firestoreService.saveFinanceEntry(
        userId,
        FinanceEntry(
          date: date,
          transactions: [
            Transaction(amount: 50.0, category: 'comida'),
          ],
          hadWorry: false,
        ),
      );
    }
    
    print('✅ Datos de alto estrés generados (3 días consecutivos)');
  }

  /// Genera datos de prueba que activarán alertas de sueño insuficiente
  /// Requiere 3+ días consecutivos con < 6 horas de sueño
  Future<void> generatePoorSleepData(String userId) async {
    final now = DateTime.now();
    
    // Generar 3 días consecutivos con poco sueño
    for (int i = 0; i < 3; i++) {
      final date = now.subtract(Duration(days: i));
      
      await _firestoreService.saveEmotionEntry(
        userId,
        EmotionEntry(
          date: date,
          moodLevel: 5.0,
          emotions: ['cansado'],
          notes: 'Datos de prueba - poco sueño',
        ),
      );
      
      await _firestoreService.saveHealthEntry(
        userId,
        HealthEntry(
          date: date,
          sleepHours: 5.0, // Poco sueño
          exerciseMinutes: 30,
          meals: ['desayuno', 'almuerzo', 'cena'],
        ),
      );
      
      await _firestoreService.saveStressEntry(
        userId,
        StressEntry(
          date: date,
          level: 5.0,
          triggers: [],
        ),
      );
      
      await _firestoreService.saveFinanceEntry(
        userId,
        FinanceEntry(
          date: date,
          transactions: [
            Transaction(amount: 50.0, category: 'comida'),
          ],
          hadWorry: false,
        ),
      );
    }
    
    print('✅ Datos de poco sueño generados (3 días consecutivos)');
  }

  /// Genera datos de prueba que activarán alertas de preocupaciones financieras
  /// Requiere 3+ días consecutivos con hadWorry = true
  Future<void> generateFinancialWorryData(String userId) async {
    final now = DateTime.now();
    
    // Generar 3 días consecutivos con preocupaciones financieras
    for (int i = 0; i < 3; i++) {
      final date = now.subtract(Duration(days: i));
      
      await _firestoreService.saveEmotionEntry(
        userId,
        EmotionEntry(
          date: date,
          moodLevel: 5.0,
          emotions: ['preocupado'],
          notes: 'Datos de prueba - preocupaciones financieras',
        ),
      );
      
      await _firestoreService.saveHealthEntry(
        userId,
        HealthEntry(
          date: date,
          sleepHours: 7.0,
          exerciseMinutes: 30,
          meals: ['desayuno', 'almuerzo', 'cena'],
        ),
      );
      
      await _firestoreService.saveStressEntry(
        userId,
        StressEntry(
          date: date,
          level: 5.0,
          triggers: [],
        ),
      );
      
      await _firestoreService.saveFinanceEntry(
        userId,
        FinanceEntry(
          date: date,
          transactions: [
            Transaction(amount: 50.0, category: 'comida'),
          ],
          hadWorry: true, // Preocupación financiera
        ),
      );
    }
    
    print('✅ Datos de preocupaciones financieras generados (3 días consecutivos)');
  }

  /// Genera datos de prueba que activarán alertas de patrón combinado
  /// Bajo ánimo + Alto estrés simultáneo
  Future<void> generateCombinedPatternData(String userId) async {
    final now = DateTime.now();
    
    // Generar 3 días con bajo ánimo Y alto estrés
    for (int i = 0; i < 3; i++) {
      final date = now.subtract(Duration(days: i));
      
      await _firestoreService.saveEmotionEntry(
        userId,
        EmotionEntry(
          date: date,
          moodLevel: 2.5, // Bajo ánimo
          emotions: ['triste', 'ansioso'],
          notes: 'Datos de prueba - patrón combinado',
        ),
      );
      
      await _firestoreService.saveHealthEntry(
        userId,
        HealthEntry(
          date: date,
          sleepHours: 7.0,
          exerciseMinutes: 30,
          meals: ['desayuno', 'almuerzo', 'cena'],
        ),
      );
      
      await _firestoreService.saveStressEntry(
        userId,
        StressEntry(
          date: date,
          level: 8.0, // Alto estrés
          triggers: ['trabajo', 'personal'],
        ),
      );
      
      await _firestoreService.saveFinanceEntry(
        userId,
        FinanceEntry(
          date: date,
          transactions: [
            Transaction(amount: 50.0, category: 'comida'),
          ],
          hadWorry: false,
        ),
      );
    }
    
    print('✅ Datos de patrón combinado generados (bajo ánimo + alto estrés)');
  }

  /// Limpia todos los datos de prueba del usuario
  Future<void> cleanupTestData(String userId) async {
    // Nota: Esto requeriría implementar métodos de eliminación en FirestoreService
    // Por ahora, solo informamos al usuario
    print('⚠️  Para limpiar datos de prueba, elimínalos manualmente desde Firebase Console');
    print('   Ruta: users/$userId/emotions, health, finances, stress');
  }
}
