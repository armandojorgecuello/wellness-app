# 📱 Guía Completa: Widgets de Emergencia en Pantalla de Bloqueo

## 🎯 Resumen

Se han creado widgets nativos para que el botón de emergencia aparezca en la **pantalla de bloqueo real** de Android e iOS, no solo dentro de la app.

---

## 🤖 Android - Widget de Pantalla de Bloqueo

### ✅ Lo que se ha creado:

1. **`EmergencyWidgetProvider.kt`** - Lógica del widget nativo
2. **`emergency_widget.xml`** - Diseño del widget
3. **`emergency_button_background.xml`** - Estilo del botón
4. **`emergency_widget_info.xml`** - Configuración del widget
5. **`AndroidManifest.xml`** - Registro del widget (actualizado)

### 📋 Cómo usar en Android:

1. **Compilar la app:**
   ```bash
   flutter build apk
   # o
   flutter build appbundle
   ```

2. **Instalar en el dispositivo**

3. **Agregar el widget:**
   - Mantén presionado en la pantalla de inicio
   - Selecciona "Widgets"
   - Busca "Wellness" o "Emergencia"
   - Arrastra el widget a la pantalla

4. **Agregar a pantalla de bloqueo (si está disponible):**
   - Ve a Configuración → Pantalla de bloqueo → Widgets
   - O mantén presionado en la pantalla de bloqueo
   - Selecciona el widget de emergencia

### ⚠️ Notas importantes Android:

- El widget funciona en pantalla de inicio en todos los dispositivos Android 5.0+
- La pantalla de bloqueo depende del fabricante (Samsung, Xiaomi, etc.)
- Algunos dispositivos pueden tener restricciones adicionales
- El widget requiere permisos de llamadas telefónicas

---

## 🍎 iOS - Widget de Pantalla de Inicio y Bloqueo

### ✅ Lo que se ha creado:

1. **`EmergencyWidget.swift`** - Código del widget usando WidgetKit
2. **`Info.plist`** - Configuración de la extensión
3. **`README_IOS_WIDGET.md`** - Guía detallada de implementación

### 📋 Cómo implementar en iOS:

**IMPORTANTE:** iOS requiere crear una Widget Extension en Xcode. Los archivos están listos, pero necesitas:

1. **Abrir el proyecto en Xcode:**
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Crear la Widget Extension:**
   - File → New → Target
   - Selecciona "Widget Extension"
   - Nombre: `WellnessWidget`
   - Copia `EmergencyWidget.swift` a la extensión

3. **Configurar URL Scheme:**
   - En el target principal, agrega URL Type: `wellnessapp`
   - Esto permite que el widget abra la app

4. **Seguir la guía completa:**
   - Lee `ios/WidgetExtension/README_IOS_WIDGET.md` para pasos detallados

### ⚠️ Notas importantes iOS:

- Requiere iOS 14.0+ para widgets en pantalla de inicio
- Requiere iOS 16.0+ para widgets en pantalla de bloqueo
- Los widgets no pueden realizar acciones directamente (solo abren la app)
- Necesitas Xcode para crear la extensión

---

## 🔄 Diferencias entre Android e iOS

| Característica | Android | iOS |
|---------------|---------|-----|
| **Acción directa** | ✅ Puede llamar directamente | ❌ Solo abre la app |
| **Pantalla de bloqueo** | ⚠️ Depende del fabricante | ✅ iOS 16+ |
| **Configuración** | ✅ Listo para usar | ⚠️ Requiere Xcode |
| **Actualización** | Manual | Automática (cada 15 min) |
| **Permisos** | Runtime | Declarativos |

---

## 🚀 Próximos Pasos

### Para Android:
1. ✅ Compilar la app
2. ✅ Probar el widget en un dispositivo
3. ⚠️ Ajustar el diseño si es necesario
4. ⚠️ Personalizar el número de emergencia

### Para iOS:
1. ⚠️ Abrir proyecto en Xcode
2. ⚠️ Crear Widget Extension
3. ⚠️ Copiar archivos proporcionados
4. ⚠️ Configurar URL Scheme
5. ⚠️ Probar en dispositivo iOS 14+

---

## 📚 Archivos Creados

### Android:
- `android/app/src/main/kotlin/com/wellnessapp/mobile/EmergencyWidgetProvider.kt`
- `android/app/src/main/res/layout/emergency_widget.xml`
- `android/app/src/main/res/drawable/emergency_button_background.xml`
- `android/app/src/main/res/xml/emergency_widget_info.xml`
- `android/app/src/main/res/values/strings.xml`

### iOS:
- `ios/WidgetExtension/EmergencyWidget.swift`
- `ios/WidgetExtension/Info.plist`
- `ios/WidgetExtension/README_IOS_WIDGET.md`

### Documentación:
- `README_WIDGETS.md` - Guía general de uso
- `GUIA_WIDGETS_PANTALLA_BLOQUEO.md` - Este archivo

---

## 🐛 Solución de Problemas

### Android - Widget no aparece:
- Verifica que `AndroidManifest.xml` tenga el receiver registrado
- Asegúrate de que los archivos XML estén en las carpetas correctas
- Limpia y recompila: `flutter clean && flutter build apk`

### iOS - Widget no funciona:
- Verifica que la extensión esté creada en Xcode
- Asegúrate de tener iOS 14+ en el dispositivo
- Lee `ios/WidgetExtension/README_IOS_WIDGET.md` para más detalles

---

## 💡 Mejoras Futuras

1. **Compartir datos entre app y widget:**
   - Usar App Groups en iOS
   - Usar SharedPreferences en Android

2. **Personalización:**
   - Permitir cambiar el número desde la app
   - Sincronizar configuración con el widget

3. **Múltiples tamaños:**
   - Widget pequeño y grande
   - Diferentes layouts según el tamaño

---

## 📞 Soporte

Si tienes problemas:
1. Revisa los archivos README específicos
2. Verifica los logs de compilación
3. Consulta la documentación oficial de WidgetKit (iOS) y App Widgets (Android)
