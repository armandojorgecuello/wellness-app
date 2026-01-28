# Widgets de Pantalla de Bloqueo - Guía de Uso

Esta guía explica cómo usar los widgets de emergencia en la pantalla de bloqueo real de Android e iOS.

## 📱 Android - Widget de Pantalla de Bloqueo

### Cómo agregar el widget en Android:

1. **Desbloquear el dispositivo** (necesario para agregar widgets)

2. **Agregar el widget:**
   - Mantén presionado en un espacio vacío de la pantalla de inicio
   - Selecciona "Widgets" o "Widgets" del menú
   - Busca "Wellness" o "Emergencia"
   - Selecciona el widget de emergencia
   - Arrástralo a la pantalla de inicio

3. **Agregar a la pantalla de bloqueo (si está disponible):**
   - Ve a Configuración → Pantalla de bloqueo → Widgets
   - O mantén presionado en la pantalla de bloqueo
   - Selecciona el widget de emergencia de Wellness

### Características del widget Android:

- ✅ Botón grande y visible con icono de emergencia
- ✅ Muestra el número de emergencia configurado
- ✅ Un solo toque para realizar la llamada
- ✅ Funciona incluso cuando el dispositivo está bloqueado (si el fabricante lo permite)

### Limitaciones:

- No todos los dispositivos Android permiten widgets en la pantalla de bloqueo
- Algunos fabricantes (Samsung, Xiaomi, etc.) pueden tener restricciones adicionales
- Requiere Android 5.0 (API 21) o superior

---

## 🍎 iOS - Widget de Pantalla de Inicio y Bloqueo

### Cómo agregar el widget en iOS:

1. **Agregar a la pantalla de inicio:**
   - Mantén presionado en un espacio vacío de la pantalla de inicio
   - Toca el botón "+" en la esquina superior izquierda
   - Busca "Wellness" en la lista de widgets
   - Selecciona el widget de emergencia
   - Elige el tamaño (pequeño, mediano o grande)
   - Toca "Agregar widget"

2. **Agregar a la pantalla de bloqueo (iOS 16+):**
   - Ve a Configuración → Pantalla de bloqueo
   - Toca "Personalizar"
   - Toca "Agregar widgets"
   - Busca "Wellness - Emergencia"
   - Agrega el widget

### Características del widget iOS:

- ✅ Diseño nativo de iOS con WidgetKit
- ✅ Actualización automática
- ✅ Acceso rápido desde la pantalla de inicio
- ✅ Disponible en la pantalla de bloqueo (iOS 16+)

### Limitaciones:

- Los widgets de iOS no pueden realizar acciones directamente (solo abren la app)
- Requiere iOS 14.0 o superior para widgets en pantalla de inicio
- Requiere iOS 16.0 o superior para widgets en pantalla de bloqueo

---

## 🔧 Configuración Técnica

### Android

El widget está configurado en:
- `EmergencyWidgetProvider.kt` - Lógica del widget
- `emergency_widget.xml` - Layout del widget
- `emergency_widget_info.xml` - Configuración del widget
- `AndroidManifest.xml` - Registro del widget

### iOS

El widget requiere una extensión de WidgetKit que debe crearse en Xcode:
1. Abrir el proyecto en Xcode
2. File → New → Target
3. Seleccionar "Widget Extension"
4. Configurar el widget con el código proporcionado

---

## 🚨 Uso del Widget

### Android:
1. Toca el botón de emergencia en el widget
2. Si tienes permisos, la llamada se realizará inmediatamente
3. Si no tienes permisos, se abrirá la app para solicitarlos

### iOS:
1. Toca el widget de emergencia
2. Se abrirá la app de Wellness
3. La app realizará la llamada de emergencia automáticamente

---

## ⚠️ Notas Importantes

1. **Permisos**: Ambos sistemas requieren permisos de llamadas telefónicas
2. **Número de emergencia**: El widget usa el número configurado en la app o el número por defecto del país
3. **Actualización**: Los widgets se actualizan automáticamente cuando cambias la configuración en la app
4. **Batería**: Los widgets tienen un impacto mínimo en la batería

---

## 🐛 Solución de Problemas

### Android:
- Si el widget no aparece: Verifica que la app esté instalada correctamente
- Si no funciona en pantalla de bloqueo: Tu dispositivo puede no soportar widgets en pantalla de bloqueo
- Si la llamada no se realiza: Verifica los permisos en Configuración → Apps → Wellness → Permisos

### iOS:
- Si el widget no aparece: Asegúrate de tener iOS 14+ y que la app esté instalada
- Si no funciona en pantalla de bloqueo: Requiere iOS 16+
- Si no se abre la app: Verifica que la app esté instalada y actualizada

---

## 📝 Próximos Pasos

Para completar la implementación de iOS, necesitas:
1. Abrir el proyecto en Xcode
2. Crear una Widget Extension
3. Implementar el código del widget usando WidgetKit
4. Configurar el widget en el Info.plist de la extensión
