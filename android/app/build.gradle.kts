import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val pubspecFile = rootProject.file("../pubspec.yaml")
var appVersionName = flutter.versionName ?: "1.0.0"
var appVersionCode = flutter.versionCode ?: 1

if (pubspecFile.exists()) {
    pubspecFile.forEachLine { line ->
        val trimmed = line.trim()
        if (trimmed.startsWith("version:")) {
            val vStr = trimmed.substringAfter("version:").trim().removeSurrounding("\"").removeSurrounding("'")
            val parts = vStr.split("+")
            if (parts.isNotEmpty() && parts[0].isNotBlank()) appVersionName = parts[0].trim()
            if (parts.size > 1 && parts[1].isNotBlank()) {
                val parsedCode = parts[1].trim().toIntOrNull()
                if (parsedCode != null) appVersionCode = parsedCode
            }
        }
    }
}

if (flutter.versionCode != null && flutter.versionCode > appVersionCode) {
    appVersionCode = flutter.versionCode
}
if (!flutter.versionName.isNullOrBlank() && flutter.versionName != "1.0.0") {
    appVersionName = flutter.versionName
}

android {
    namespace = "com.seawala.store"
    compileSdk = 36

    defaultConfig {
        multiDexEnabled = true
        applicationId = "com.seawala.store"
        minSdk = 24
        targetSdk = 36
        versionCode = appVersionCode
        versionName = appVersionName
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { rootProject.file(it as String) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("com.google.firebase:firebase-messaging:23.4.1")
}
