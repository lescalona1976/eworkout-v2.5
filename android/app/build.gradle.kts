plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.stelliscorp.eworkout"
    compileSdk = 37 // flutter_local_notifications 23 lo exige (su README); targetSdk sigue el de Flutter
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Los recordatorios (flutter_local_notifications) lo exigen para programar avisos en los Android viejos.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // El mismo identificador de la 2.3.1: la 2.5 la actualiza en las tiendas.
        applicationId = "com.stelliscorp.eworkout"
        // El mismo mínimo de la 2.3.1 (Android 7.0).
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // La versión y el build salen del pubspec (2.5.0+250).
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Provisional: la firma de publicación se configura aparte, sin credenciales en el repositorio.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
