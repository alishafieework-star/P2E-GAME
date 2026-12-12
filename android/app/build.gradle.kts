import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// P9: release signing comes from a gitignored android/key.properties
// (storeFile, storePassword, keyAlias, keyPassword). Without it a release build
// fails, unless -PallowDebugSigning=true is passed for a local demo (D-150).
val keyProps = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKey = keyProps.getProperty("storeFile") != null

android {
    namespace = "ir.mci.mygame.p2e"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // D-042: provisional; publisher confirmation required before external distribution.
        applicationId = "ir.mci.mygame.p2e"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = rootProject.file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else if (project.hasProperty("allowDebugSigning") ||
                gradle.startParameter.taskNames.none { it.contains("release", ignoreCase = true) }
            ) {
                // A debug or profile build, or an explicit local demo build.
                signingConfigs.getByName("debug")
            } else {
                throw GradleException(
                    "No android/key.properties: a release build needs the publisher keystore. " +
                        "Pass -PallowDebugSigning=true only for a local demo build."
                )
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

dependencies {
    implementation("androidx.core:core:1.13.1")
    // D-156: SMS User Consent. Pinned so the Play services client stays stable.
    implementation("com.google.android.gms:play-services-auth-api-phone:18.2.0")
}
