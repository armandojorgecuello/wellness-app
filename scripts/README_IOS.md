# Despliegue de iOS sin App Store

## ⚠️ Importante: Firma Requerida

**iOS requiere firma obligatoriamente** para cualquier distribución. No es posible distribuir apps iOS sin firma. Sin embargo, puedes distribuir **sin pasar por la App Store** usando Firebase App Distribution.

## 📋 Requisitos

### 1. Cuenta de Desarrollador de Apple
- **Opción gratuita**: Cuenta Apple ID (permite desarrollo y testing en tu propio dispositivo)
- **Opción de pago**: Apple Developer Program ($99/año) - Permite distribuir a otros dispositivos

### 2. Configuración de Firma en Xcode

#### Opción A: Firma Automática (Recomendada)
1. Abre el proyecto en Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```
2. Selecciona el target "Runner"
3. Ve a "Signing & Capabilities"
4. Marca "Automatically manage signing"
5. Selecciona tu Team (tu cuenta de Apple)

#### Opción B: Firma Manual
Si prefieres configurar manualmente, necesitarás:
- Certificado de desarrollador
- Provisioning Profile
- Configurar en Xcode → Signing & Capabilities

### 3. Firebase CLI
```bash
# Instalar Firebase CLI (si no está instalado)
npm install -g firebase-tools

# Autenticarse
firebase login
```

## 🚀 Desplegar a Firebase App Distribution

### Método 1: Usando el Script (Recomendado)
```bash
./scripts/deploy_ios.sh
```

### Método 2: Manual
```bash
# 1. Construir el IPA
flutter build ipa --release

# 2. Subir a Firebase App Distribution
firebase appdistribution:distribute build/ios/ipa/wellness_app.ipa \
    --app "1:921038937535:ios:68bb27d150a7f8984c550a" \
    --release-notes "Build de iOS" \
    --groups "testers"
```

## 📱 Agregar Testers

1. Ve a [Firebase Console](https://console.firebase.google.com/project/wellness-app-6ed08/appdistribution)
2. Ve a "Testers & Groups"
3. Crea un grupo llamado "testers" o agrega emails individuales
4. Los testers recibirán un email con el enlace para descargar la app

## 🔐 Tipos de Firma para iOS

### Development Signing
- **Para**: Desarrollo y testing en tu propio dispositivo
- **Requisito**: Cuenta Apple ID gratuita
- **Limitación**: Solo funciona en tu dispositivo

### Ad-Hoc Distribution
- **Para**: Distribuir a dispositivos específicos (hasta 100)
- **Requisito**: Apple Developer Program ($99/año)
- **Ventaja**: No requiere App Store, funciona con Firebase App Distribution

### Enterprise Distribution
- **Para**: Distribución interna en empresas
- **Requisito**: Apple Enterprise Program ($299/año)
- **Limitación**: Solo para empresas

## ⚡ Solución Rápida: Firma Automática

Si solo quieres probar en tu dispositivo:

1. Conecta tu iPhone/iPad
2. Abre Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```
3. Selecciona tu dispositivo en el selector de dispositivos
4. Configura firma automática (Xcode lo hará automáticamente)
5. Ejecuta desde Xcode o Flutter:
   ```bash
   flutter run --release
   ```

## 📝 Notas Importantes

- **La firma es obligatoria**: iOS no permite apps sin firma por seguridad
- **Sin App Store**: Firebase App Distribution permite distribuir sin pasar por App Store
- **TestFlight**: Alternativa de Apple (también requiere firma y cuenta de desarrollador)
- **Límites de Ad-Hoc**: Máximo 100 dispositivos con Ad-Hoc distribution

## 🆘 Solución de Problemas

### Error: "No signing certificate found"
- Configura firma automática en Xcode
- O crea un certificado en [Apple Developer Portal](https://developer.apple.com)

### Error: "Provisioning profile not found"
- Xcode puede crear uno automáticamente con firma automática
- O crea uno en Apple Developer Portal

### Error: "Device not registered"
- Agrega el UDID del dispositivo en Apple Developer Portal
- O usa firma automática que Xcode maneja esto automáticamente
