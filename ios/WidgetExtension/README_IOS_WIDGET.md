# Widget de Emergencia para iOS - Guía de Implementación

Esta guía explica cómo implementar el widget de emergencia en iOS usando WidgetKit.

## 📋 Requisitos Previos

- Xcode 14.0 o superior
- iOS 14.0+ para widgets en pantalla de inicio
- iOS 16.0+ para widgets en pantalla de bloqueo
- Proyecto Flutter configurado

## 🚀 Pasos de Implementación

### 1. Crear la Widget Extension en Xcode

1. Abre el proyecto en Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. En Xcode, ve a **File → New → Target**

3. Selecciona **Widget Extension** y haz clic en **Next**

4. Configura la extensión:
   - **Product Name**: `WellnessWidget`
   - **Organization Identifier**: (el mismo que tu app)
   - **Language**: Swift
   - **Include Configuration Intent**: No (para simplificar)
   - Haz clic en **Finish**

5. Cuando Xcode pregunte si quieres activar el scheme, selecciona **Activate**

### 2. Copiar los Archivos

1. Copia `EmergencyWidget.swift` a la carpeta de la extensión:
   - Ubicación: `ios/WellnessWidget/EmergencyWidget.swift`

2. Reemplaza el contenido de `Info.plist` de la extensión con el proporcionado

### 3. Configurar el App Group (Opcional pero Recomendado)

Para compartir datos entre la app y el widget:

1. En Xcode, selecciona el target de la app principal
2. Ve a **Signing & Capabilities**
3. Haz clic en **+ Capability**
4. Agrega **App Groups**
5. Crea un nuevo grupo: `group.com.wellnessapp.mobile`
6. Repite el proceso para el target del widget

### 4. Configurar URL Scheme

Para que el widget abra la app:

1. En Xcode, selecciona el target de la app principal
2. Ve a **Info** tab
3. Expande **URL Types**
4. Agrega un nuevo URL Type:
   - **Identifier**: `wellnessapp`
   - **URL Schemes**: `wellnessapp`

### 5. Manejar la URL en Flutter

En `lib/main.dart` o donde manejes las rutas, agrega:

```dart
import 'package:flutter/material.dart';
import 'package:uni_links/uni_links.dart'; // Necesitas agregar este paquete

// En el método initState o similar:
Future<void> initUniLinks() async {
  try {
    final initialLink = await getInitialLink();
    if (initialLink != null) {
      _handleDeepLink(initialLink);
    }
  } catch (e) {
    // Manejar error
  }

  // Escuchar enlaces mientras la app está corriendo
  linkStream.listen((String? link) {
    if (link != null) {
      _handleDeepLink(link);
    }
  });
}

void _handleDeepLink(String link) {
  final uri = Uri.parse(link);
  if (uri.scheme == 'wellnessapp' && uri.host == 'emergency') {
    final number = uri.queryParameters['number'] ?? '123';
    // Navegar a la pantalla de emergencia o realizar la llamada
    Navigator.pushNamed(context, AppRoutes.emergency);
  }
}
```

### 6. Agregar Dependencia

En `pubspec.yaml`:

```yaml
dependencies:
  uni_links: ^0.5.1
```

Luego ejecuta:
```bash
flutter pub get
```

## 🎨 Personalización

### Cambiar el Número de Emergencia

Edita `EmergencyWidget.swift` y modifica el número por defecto en `EmergencyProvider`:

```swift
func getSnapshot(in context: Context, completion: @escaping (EmergencyEntry) -> ()) {
    let entry = EmergencyEntry(date: Date(), emergencyNumber: "911") // Cambiar aquí
    completion(entry)
}
```

### Cambiar el Diseño

Modifica los structs `SmallEmergencyView` y `MediumEmergencyView` en `EmergencyWidget.swift` para personalizar colores, fuentes y layout.

## 📱 Probar el Widget

1. Compila y ejecuta la app en un dispositivo o simulador iOS 14+
2. Mantén presionado en la pantalla de inicio
3. Toca el botón "+" en la esquina superior izquierda
4. Busca "Wellness" en la lista de widgets
5. Selecciona el widget de emergencia
6. Elige el tamaño y agrégalo

## 🔧 Solución de Problemas

### El widget no aparece

- Verifica que la extensión esté compilada correctamente
- Asegúrate de tener iOS 14+ en el dispositivo/simulador
- Limpia el build: Product → Clean Build Folder

### El widget no abre la app

- Verifica que el URL scheme esté configurado correctamente
- Asegúrate de que `uni_links` esté configurado en Flutter
- Verifica los logs de Xcode para errores

### El widget muestra datos incorrectos

- Verifica que el `TimelineProvider` esté actualizando correctamente
- Considera usar App Groups para compartir datos entre la app y el widget

## 📚 Recursos Adicionales

- [WidgetKit Documentation](https://developer.apple.com/documentation/widgetkit)
- [Creating a Widget Extension](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension)
- [uni_links Package](https://pub.dev/packages/uni_links)

## ⚠️ Notas Importantes

1. Los widgets de iOS tienen limitaciones de actualización (máximo cada 15 minutos)
2. Los widgets no pueden realizar acciones directamente, solo abrir la app
3. El tamaño del widget está limitado por el sistema
4. Los widgets en pantalla de bloqueo requieren iOS 16+
