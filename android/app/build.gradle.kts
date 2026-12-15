import java.io.FileInputStream
import java.util.Properties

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

    // La firma de las tiendas: la llave de subida de la 2.3.1 (alias `upload`, huella SHA1 4A:B9:…:73:56), la que espera Google
    // Play. `android/key.properties` y `android/app/upload-keystore.jks` no van al repositorio (.gitignore); se copian de la 2.3.1.
    // Sin ellos, el build de release falla con un error claro en vez de firmar con la llave de depuración (precedente de eAuction
    // 2.0, 20-Nov-2026: Play rechazó así su primer bundle).
    val keystorePropertiesFile = rootProject.file("key.properties")
    val keystoreProperties = Properties()
    if (keystorePropertiesFile.exists()) FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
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
            val releaseTask = gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }
            if (releaseTask && !keystorePropertiesFile.exists()) {
                throw GradleException("Falta android/key.properties: el release se firma con la llave de subida de la 2.3.1.")
            }
            signingConfig = signingConfigs.getByName("release")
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
