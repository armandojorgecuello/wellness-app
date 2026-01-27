import * as functions from 'firebase-functions';

export const getGeminiApiKey = (): string => {
  const apiKey = functions.config().gemini?.api_key;
  if (!apiKey) {
    throw new Error('Gemini API key not configured. Run: firebase functions:config:set gemini.api_key="YOUR_KEY"');
  }
  return apiKey;
};

export const getGeminiApiUrl = (): string => {
  return 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';
};
