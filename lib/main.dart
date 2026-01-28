import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'config/env_config.dart';
import 'data/local/services/local_database_service.dart';
import 'data/local/services/sync_service.dart';
import 'firebase_options.dart';
import 'services/firestore_service.dart';
import 'services/home_widget_service.dart';
import 'services/notification_service.dart';
import 'services/smart_reminders_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar variables de entorno ANTES de Firebase
  await EnvConfig.init();

  // Validar configuración crítica
  if (!EnvConfig.validateConfig()) {
    final missing = EnvConfig.getMissingVars();
    debugPrint('Variables de entorno faltantes: $missing');
    debugPrint('Por favor, configura el archivo .env');
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializar base de datos local (Isar) para modo offline
  try {
    await LocalDatabaseService.instance.initialize();
    debugPrint('Base de datos local inicializada');
  } catch (e) {
    debugPrint('Error al inicializar base de datos local: $e');
  }

  // Inicializar servicio de sincronización
  try {
    await SyncService.initialize(
      localDb: LocalDatabaseService.instance,
      firestoreService: FirestoreService(),
    );
    debugPrint('Servicio de sincronización inicializado');
  } catch (e) {
    debugPrint('Error al inicializar servicio de sincronización: $e');
  }

  // Inicializar servicio de notificaciones
  try {
    await NotificationService().initialize();
  } catch (e) {
    debugPrint('Error al inicializar notificaciones: $e');
  }

  // Inicializar servicio de widgets de pantalla de inicio
  try {
    await HomeWidgetService.initialize();
    debugPrint('Servicio de widgets inicializado');
  } catch (e) {
    debugPrint('Error al inicializar widgets: $e');
  }

  // Inicializar servicio de recordatorios inteligentes
  try {
    final smartRemindersService = SmartRemindersService();
    await smartRemindersService.initialize();
    
    // Programar recordatorios recurrentes si están habilitados
    final enabled = await smartRemindersService.areSmartRemindersEnabled();
    if (enabled) {
      await smartRemindersService.scheduleHydrationReminders();
      await smartRemindersService.scheduleRestReminders();
    }
  } catch (e) {
    debugPrint('Error al inicializar recordatorios inteligentes: $e');
  }

  runApp(
    const ProviderScope(
      child: WellnessApp(),
    ),
  );
}
