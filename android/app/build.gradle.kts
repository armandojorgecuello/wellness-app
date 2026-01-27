import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.firebase.appdistribution")
}

android {
    namespace = "com.wellnessapp.mobile"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Application ID único para Google Play Store
        // IMPORTANTE: Cambia esto a tu dominio real (ej: com.tudominio.wellnessapp)
        applicationId = "com.wellnessapp.mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // No configurar ndk.abiFilters cuando se usan splits
        // Los splits manejan las ABIs automáticamente
    }
    
    // Configuración de signing para release
    signingConfigs {
        create("release") {
            val keystorePropertiesFile = rootProject.file("key.properties")
            if (keystorePropertiesFile.exists()) {
                val keystoreProperties = Properties()
                keystorePropertiesFile.inputStream().use {
                    keystoreProperties.load(it)
                }
                keyAlias = keystoreProperties.getProperty("keyAlias") ?: ""
                keyPassword = keystoreProperties.getProperty("keyPassword") ?: ""
                val storeFileProp = keystoreProperties.getProperty("storeFile")
                if (storeFileProp != null) {
                    // El keystore está en android/app/upload-keystore.jks
                    // Usar rootProject para construir la ruta correctamente
                    storeFile = rootProject.file("app/$storeFileProp")
                }
                storePassword = keystoreProperties.getProperty("storePassword") ?: ""
            }
        }
    }

    buildTypes {
        release {
            // Usar signing config de release (producción)
            signingConfig = signingConfigs.getByName("release")
            
            // Habilitar minificación y ofuscación
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            
            // Optimizaciones adicionales para reducir tamaño
            isDebuggable = false
            isJniDebuggable = false
            
            // Configuración de Firebase App Distribution
            firebaseAppDistribution {
                appId = "1:921038937535:android:30ccf5bf690158094c550a"
                releaseNotes = "Build de producción"
                // Usar APK (AAB requiere vinculación con Google Play)
                artifactType = "APK"
                // Descomentar y configurar cuando crees el grupo en Firebase Console:
                // groups = "testers"
                // O especificar emails directamente:
                // testers = "email1@example.com,email2@example.com"
            }
        }
    }
    
    // Configuración de splits para reducir tamaño del APK
    splits {
        abi {
            isEnable = true
            reset()
            // Solo incluir arm64-v8a (la arquitectura más común en dispositivos modernos)
            include("arm64-v8a")
            isUniversalApk = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")

    // Google Play Services Location para FusedLocationProviderClient
    implementation("com.google.android.gms:play-services-location:21.1.0")
}
