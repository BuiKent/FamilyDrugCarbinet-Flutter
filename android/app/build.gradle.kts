import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Load signing properties from key.properties
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasKeystore = keystorePropertiesFile.exists()
if (hasKeystore) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

// Load local.properties for Ad IDs and other config
val localPropertiesFile = rootProject.file("local.properties")
val localProperties = Properties()
if (localPropertiesFile.exists()) {
    localProperties.load(localPropertiesFile.inputStream())
}

// Ad Unit IDs - fallback to test IDs if not defined
val bannerAdUnitId = localProperties.getProperty("ADMOB_BANNER_ID", "ca-app-pub-3940256099942544/9214589741")
val interstitialAdUnitId = localProperties.getProperty("ADMOB_INTERSTITIAL_ID", "ca-app-pub-3940256099942544/1033173712")
val appOpenAdUnitId = localProperties.getProperty("ADMOB_APP_OPEN_ID", "ca-app-pub-3940256099942544/9257395921")

android {
    namespace = "com.superkent.familydrugcarbinet"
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
        applicationId = "com.superkent.familydrugcarbinet"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Pass Ad IDs to native code and Flutter via resValue
        resValue("string", "admob_banner_id", bannerAdUnitId)
        resValue("string", "admob_interstitial_id", interstitialAdUnitId)
        resValue("string", "admob_app_open_id", appOpenAdUnitId)
    }

    // ===========================================
    // SIGNING CONFIGS
    // ===========================================
    signingConfigs {
        // Release signing config - uses key.properties
        if (hasKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    // ===========================================
    // BUILD TYPES
    // ===========================================
    buildTypes {
        debug {
            // Debug builds use debug keystore automatically
            isDebuggable = true
            isMinifyEnabled = false
            isShrinkResources = false
            // NOTE: applicationIdSuffix removed - Firebase google-services.json
            // only has config for com.superkent.familydrugcarbinet
            versionNameSuffix = "-debug"
        }

        release {
            // Use release keystore if available, otherwise fall back to debug
            signingConfig = if (hasKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }

            // ProGuard/R8 optimization for release builds
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    // ===========================================
    // BUILD FEATURES
    // ===========================================
    buildFeatures {
        buildConfig = true
    }
}

flutter {
    source = "../.."
}
