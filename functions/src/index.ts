import * as admin from 'firebase-admin';

admin.initializeApp();

// Import AI functions
export { analyzeCorrelations } from './functions/ai/analyzeCorrelations';
export { generateRoutine } from './functions/ai/generateRoutine';
export { chatWithAI } from './functions/ai/chatWithAI';
export { getDailyRecommendations } from './functions/ai/getDailyRecommendations';

// Import notification functions
export { generateDailyTips, sendScheduledNotifications } from './functions/notifications/scheduledNotifications';
