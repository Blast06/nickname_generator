import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de subida (upload key) para Google Play. Se lee de android/key.properties,
// que NO va al repo (.gitignore). En CI lo crea el workflow de tiendas desde los
// secrets. Si el archivo no existe (build local o CI sin secrets), el release
// se firma con la llave de debug, como antes, para que `flutter run --release`
// y `flutter build apk` sigan funcionando.
val archivoLlave = rootProject.file("key.properties")
val propiedadesLlave = Properties().apply {
    if (archivoLlave.exists()) load(FileInputStream(archivoLlave))
}
val hayLlaveDeSubida = archivoLlave.exists()

android {
    namespace = "com.nickname.generatorff"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.nickname.generatorff"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AdMob: ID de app de PRUEBA de Google para debug.
        manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
    }

    signingConfigs {
        if (hayLlaveDeSubida) {
            create("subida") {
                keyAlias = propiedadesLlave.getProperty("keyAlias")
                keyPassword = propiedadesLlave.getProperty("keyPassword")
                storeFile = file(propiedadesLlave.getProperty("storeFile"))
                storePassword = propiedadesLlave.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Llave de subida si hay key.properties; si no, la de debug.
            signingConfig = if (hayLlaveDeSubida) {
                signingConfigs.getByName("subida")
            } else {
                signingConfigs.getByName("debug")
            }
            // AdMob: ID real de la app de Android, solo en release.
            manifestPlaceholders["admobAppId"] = "ca-app-pub-4473546092325949~7701039588"
        }
    }
}

flutter {
    source = "../.."
}

// Firebase Crashlytics. google-services lee android/app/google-services.json
// y el plugin de Crashlytics sube el mapeo de R8 en cada build release, para
// que los fallos nativos salgan con nombres legibles. Sin el archivo, la app
// compila igual y sin reporte de fallos.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}
