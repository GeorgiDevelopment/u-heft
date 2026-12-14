import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Upload-Schlüssel für Google Play (nicht im Repo).
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "de.georgidevelopment.uheft"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Endgültig: kann nach dem ersten Play-Upload nicht mehr geändert werden.
        applicationId = "de.georgidevelopment.uheft"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystoreProperties.containsKey("storeFile")) {
            create("upload") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    packaging {
        // Flutter baut kein 32-Bit-x86 – die ONNX-Runtime-Bibliothek dafür nicht mitliefern.
        // Native Bibliotheken komprimiert packen: ONNX Runtime ist unkomprimiert ~19 MB
        // (arm64), so bleibt das APK kleiner als zuvor mit Tesseract.
        jniLibs {
            excludes += "lib/x86/**"
            useLegacyPackaging = true
        }
    }

    buildTypes {
        release {
            // Ohne key.properties (z. B. CI ohne Schlüssel) mit Debug-Schlüssel signieren –
            // so ein Build kann nicht zu Google Play hochgeladen werden.
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
            // Keep-Regeln für ONNX Runtime (JNI) – ohne sie stürzt die Texterkennung im Release ab.
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    // Texterkennung auf dem Gerät: PaddleOCR-Modelle (Apache 2.0) in
    // src/main/assets/ocr, ausgeführt mit ONNX Runtime (MIT). Bewusst kein
    // Google ML Kit – das sendet Nutzungsstatistiken an Google.
    // 1.23.x: ab 1.24 wächst die Bibliothek stark (u. a. WebGPU), 16-KB-Seiten werden unterstützt.
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.23.2")
    implementation("androidx.exifinterface:exifinterface:1.4.2")
    // Ordner für Sicherungen (Speicherzugriffs-Framework).
    implementation("androidx.documentfile:documentfile:1.1.0")
    // QR-Code der Kopplung lesen (Familien-Sync): reine Java-Bibliothek, offline, Apache 2.0.
    implementation("com.google.zxing:core:3.5.4")
}
