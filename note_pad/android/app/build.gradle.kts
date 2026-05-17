import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    // Google Services plugin para sa Firebase
    id("com.google.gms.google-services") 
}

// FIX: Dahil nasa loob na ng 'app' folder ang key.properties base sa image_d90a9f.png
val keystoreProperties = Properties()
val keystorePropertiesFile = project.file("key.properties") 
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.example.note_pad"
    compileSdk = flutter.compileSdkVersion
    
    // FIX: NDK version mismatch
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    kotlinOptions {
        jvmTarget = "21"
    }

    // SETUP: Digital Signature (Keystore)
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            // Hahanapin nito ang .jks file sa parehong folder (android/app/)
            val keystorePath = keystoreProperties["storeFile"] as String?
            storeFile = keystorePath?.let { project.file(it) } 
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    defaultConfig {
        applicationId = "com.example.note_pad"
        // Force to 23 para sa Firebase Firestore compatibility
        minSdk = flutter.minSdkVersion 
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        getByName("release") {
            // Dito ikinakabit ang signing config para maging SIGNED ang APK
            signingConfig = signingConfigs.getByName("release")
            
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

dependencies {
    // Firebase Bill of Materials (BOM)
    implementation(platform("com.google.firebase:firebase-bom:33.10.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-firestore")
}

flutter {
    source = "../.."
}
