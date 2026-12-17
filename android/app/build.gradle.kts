import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.example.wise_spend"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        buildConfig = true
        resValues = true
    }

    defaultConfig {
        applicationId = "com.wisespend.app"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appAuthRedirectScheme"] = "smsworkbench"
    }

    flavorDimensions += "edition"
    productFlavors {
        create("sideload") {
            dimension = "edition"
            applicationId = "com.wisespend.app.sideload"
            targetSdk = 35
            buildConfigField("String", "APP_FLAVOR", "\"sideload\"")
            resValue("string", "app_name", "SMS Workbench Sideload")
            manifestPlaceholders["widgetAuthority"] = "com.wisespend.app.sideload.widget"
        }
        create("playBankSms") {
            dimension = "edition"
            applicationId = "com.wisespend.app"
            targetSdk = 36
            buildConfigField("String", "APP_FLAVOR", "\"playBankSms\"")
            resValue("string", "app_name", "SMS Workbench")
            manifestPlaceholders["widgetAuthority"] = "com.wisespend.app.widget"
        }
        create("manual") {
            dimension = "edition"
            applicationId = "com.wisespend.app"
            targetSdk = 36
            buildConfigField("String", "APP_FLAVOR", "\"manual\"")
            resValue("string", "app_name", "SMS Workbench Manual")
            manifestPlaceholders["widgetAuthority"] = "com.wisespend.app.widget"
        }
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
