import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// One build per environment, without Gradle flavors: values come from the
// same file Dart reads (`--dart-define-from-file=env/<name>.json`), so dev,
// staging and prod install side by side with their own names.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.map { String(Base64.getDecoder().decode(it)) }
        ?.mapNotNull { entry ->
            entry.split("=", limit = 2).takeIf { it.size == 2 }?.let { it[0] to it[1] }
        }
        ?.toMap()
        ?: emptyMap()

// Release signing: android/key.properties (never committed). Without it,
// release builds fall back to debug keys so `flutter run --release` works.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.flutterkit.template_app"
    // flutter_local_notifications and androidx.core 1.19 need API 37 to compile.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Needed by flutter_local_notifications (java.time on older Android).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        resValues = true // app_name per environment (below)
    }

    defaultConfig {
        // Change this to your own reverse-domain id when starting an app.
        applicationId = "com.flutterkit.template_app"
        applicationIdSuffix = dartDefines["APP_ID_SUFFIX"].orEmpty()
        resValue("string", "app_name", dartDefines["APP_NAME"] ?: "Flutter Kit")
        // https://<DEEP_LINK_HOST>/... opens the app (AndroidManifest.xml).
        manifestPlaceholders["deepLinkHost"] =
            dartDefines["DEEP_LINK_HOST"]?.takeIf { it.isNotBlank() } ?: "example.com"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyProperties.isNotEmpty()) {
            create("release") {
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

// Kotlin must target the same JVM as Java (17), whatever JDK runs Gradle.
tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
    compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
