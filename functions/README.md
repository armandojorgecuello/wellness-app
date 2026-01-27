# Cloud Functions para Wellness App

Este directorio contiene las Cloud Functions que centralizan las llamadas a Gemini API, permitiendo:

- ✅ Caché compartido entre usuarios
- ✅ Reducción de 80-90% en llamadas a Gemini
- ✅ Notificaciones programadas compartidas
- ✅ Mejor control de costos y quota

## Instalación

```bash
cd functions
npm install
```

## Configuración

1. Configurar la API key de Gemini:

```bash
firebase functions:config:set gemini.api_key="TU_API_KEY_AQUI"
```

2. Compilar TypeScript:

```bash
npm run build
```

## Despliegue

```bash
# Desde la raíz del proyecto
firebase deploy --only functions
```

## Estructura

- `src/functions/ai/` - Funciones de IA (correlaciones, rutinas, chat, recomendaciones)
- `src/functions/notifications/` - Notificaciones programadas
- `src/services/` - Servicios (Gemini, caché)
- `src/utils/` - Utilidades (procesamiento de datos)

## Funciones Disponibles

### analyzeCorrelations
Analiza correlaciones con caché compartido. Si hay un análisis similar en caché, lo reutiliza.

### generateRoutine
Genera rutinas usando templates pre-generados. Solo usa Gemini para combinaciones nuevas.

### chatWithAI
Chat con IA. Puede usar base de conocimiento antes de llamar a Gemini.

### getDailyRecommendations
Recomendaciones diarias compartidas por categoría de usuario. Se genera una vez por categoría al día.

### generateDailyTips (Programada)
Genera consejos diarios a las 6 AM para todas las categorías.

### sendScheduledNotifications (Programada)
Envía notificaciones a usuarios a las 8 AM con los consejos del día.

## Desarrollo Local

```bash
# Iniciar emulador
npm run serve

# O usar Firebase CLI
firebase emulators:start --only functions
```

## Logs

```bash
firebase functions:log
```
