plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.sneh.ai_interview"
    compileSdk = 36 // Manually set to 34 for better compatibility with Java 21
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Updated to VERSION_21 to fix JVM target mismatch
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    kotlinOptions {
        // Updated to "21" to match compileOptions
        jvmTarget = "21"
    }

    defaultConfig {
        applicationId = "com.sneh.ai_interview"
        minSdk = flutter.minSdkVersion
        targetSdk = 35
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Signing with the debug keys for now.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
