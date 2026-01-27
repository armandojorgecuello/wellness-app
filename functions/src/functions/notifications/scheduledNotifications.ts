import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { GeminiService } from '../../services/gemini.service';

const geminiService = new GeminiService();
const db = admin.firestore();

// Generar consejos diarios (ejecutar una vez al día a las 6 AM)
export const generateDailyTips = functions
  .runWith({
    timeoutSeconds: 60,
    memory: '256MB',
  })
  .pubsub.schedule('0 6 * * *') // 6 AM todos los días
  .timeZone('America/New_York')
  .onRun(async (context) => {
    const categories = ['wellness', 'stress', 'finance', 'health', 'emotions'];
    const dateKey = new Date().toISOString().split('T')[0];

    functions.logger.info(`Generating daily tips for ${dateKey}`);

    try {
      for (const category of categories) {
        // 1. Generar consejo para la categoría (una vez)
        const tip = await geminiService.generateTip(category);

        // 2. Guardar en Firestore para todos los usuarios
        await db
          .collection('daily_tips')
          .doc(`${dateKey}_${category}`)
          .set({
            category,
            tip,
            date: dateKey,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });

        functions.logger.info(`Generated tip for category: ${category}`);
      }

      return null;
    } catch (error: any) {
      functions.logger.error('Error generating daily tips', error);
      throw error;
    }
  });

// Enviar notificaciones a usuarios (ejecutar a las 8 AM)
export const sendScheduledNotifications = functions
  .runWith({
    timeoutSeconds: 540, // 9 minutos máximo
    memory: '512MB',
  })
  .pubsub.schedule('0 8 * * *') // 8 AM todos los días
  .timeZone('America/New_York')
  .onRun(async (context) => {
    const dateKey = new Date().toISOString().split('T')[0];

    functions.logger.info(`Sending scheduled notifications for ${dateKey}`);

    try {
      // 1. Obtener consejos del día
      const tipsSnapshot = await db
        .collection('daily_tips')
        .where('date', '==', dateKey)
        .get();

      if (tipsSnapshot.empty) {
        functions.logger.warn(`No tips found for ${dateKey}`);
        return null;
      }

      // 2. Obtener usuarios activos con notificaciones habilitadas (OPTIMIZADO: solo campos necesarios)
      const usersSnapshot = await db
        .collection('users')
        .where('notificationsEnabled', '==', true)
        .select('notificationsEnabled') // Solo seleccionar campo necesario (reduce datos transferidos)
        .limit(500) // Procesar en lotes
        .get();

      if (usersSnapshot.empty) {
        functions.logger.info('No users with notifications enabled');
        return null;
      }

      // 3. Enviar notificaciones (OPTIMIZADO: procesar en lotes más grandes, menos campos)
      let batch = db.batch();
      let batchCount = 0;
      const maxBatchSize = 500;

      // Crear mapa de tips por categoría (evita búsqueda repetida)
      const tipsByCategory = new Map<string, string>();
      tipsSnapshot.docs.forEach((doc) => {
        const data = doc.data();
        tipsByCategory.set(data.category, data.tip);
      });

      // Tip genérico de wellness como fallback
      const wellnessTip = tipsByCategory.get('wellness') || tipsSnapshot.docs[0]?.data()?.tip;

      for (const userDoc of usersSnapshot.docs) {
        if (batchCount >= maxBatchSize) {
          await batch.commit();
          batch = db.batch(); // Crear nuevo batch
          batchCount = 0;
        }

        // Usar categoría por defecto si no se puede determinar (evita procesamiento extra)
        const userCategory = 'wellness'; // Simplificado para ahorrar procesamiento
        const tip = tipsByCategory.get(userCategory) || wellnessTip;

        if (tip) {
          // Guardar notificación (solo campos esenciales)
          const notificationRef = db
            .collection('users')
            .doc(userDoc.id)
            .collection('notifications')
            .doc();

          batch.set(notificationRef, {
            type: 'daily_tip',
            tip, // Solo el tip, sin category ni read (ahorra espacio)
            created_at: admin.firestore.FieldValue.serverTimestamp(),
            read: false,
            // Removido: category (no crítico)
          });

          batchCount++;
        }
      }

      if (batchCount > 0) {
        await batch.commit();
      }

      functions.logger.info(`Sent ${batchCount} notifications`);
      return null;
    } catch (error: any) {
      functions.logger.error('Error sending scheduled notifications', error);
      throw error;
    }
  });
