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
var appVersionName = flutter.versionName
var appVersionCode = flutter.versionCode

if (pubspecFile.exists()) {
    pubspecFile.forEachLine { line ->
        if (line.trim().startsWith("version:")) {
            val vStr = line.substringAfter("version:").trim().removeSurrounding("\"").removeSurrounding("'")
            val parts = vStr.split("+")
            if (parts.isNotEmpty()) appVersionName = parts[0].trim()
            if (parts.size > 1) appVersionCode = parts[1].trim().toIntOrNull() ?: appVersionCode
        }
    }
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

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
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
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.google.firebase:firebase-messaging:23.4.1")
}
