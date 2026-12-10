plugins {
    id("com.android.application")
    // Kotlin is built into AGP 9; the Flutter Gradle Plugin must be applied after AGP.
    id("dev.flutter.flutter-gradle-plugin")
}

val deviceTest = providers.gradleProperty("healthJournalDeviceTest").orNull == "true"
val backupProbe = providers.gradleProperty("healthJournalBackupProbe").orNull == "true"
require(!backupProbe || deviceTest) { "The backup probe requires the isolated device-test build." }
// Release signing is opt-in: only `frk release` (flutter-release-kit) sets
// FRK_RELEASE_SIGNING=1 and the FRK_ANDROID_* values, read from
// ~/.config/flutter-release/health-journal/android-signing.env outside the repo.
// Every other build uses the debug key. See docs/android-release.md.
val frkReleaseSigning = providers.environmentVariable("FRK_RELEASE_SIGNING").orNull == "1"
fun frkSigningValue(name: String): String =
    providers.environmentVariable(name).orNull?.takeIf { it.isNotBlank() }
        ?: throw GradleException("FRK_RELEASE_SIGNING=1 but $name is not set. Release with `frk release`.")
require(!deviceTest || !frkReleaseSigning) {
    "The isolated device-test package cannot use distribution signing."
}

// Configured through the public DSL type rather than the `android {}` accessor,
// which is typed to the legacy extension that AGP 10 removes.
configure<com.android.build.api.dsl.ApplicationExtension> {
    namespace = "com.repasscloud.healthjournal"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures { buildConfig = true }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.repasscloud.healthjournal"
        manifestPlaceholders["journalAppLabel"] = "Health Journal"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Google Play requires API 36 for new apps and updates from
        // 31 Aug 2026. Fail the build rather than ship a rejected bundle.
        require(flutter.targetSdkVersion >= 36) {
            "targetSdk ${flutter.targetSdkVersion} is below Google Play's minimum of 36."
        }
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (frkReleaseSigning) {
            create("release") {
                val signingStore = file(frkSigningValue("FRK_ANDROID_KEYSTORE"))
                require(signingStore.isFile) { "Android signing keystore could not be opened." }
                storeFile = signingStore
                storePassword = frkSigningValue("FRK_ANDROID_STORE_PASSWORD")
                keyAlias = frkSigningValue("FRK_ANDROID_KEY_ALIAS")
                keyPassword = frkSigningValue("FRK_ANDROID_KEY_PASSWORD")
            }
        }
    }

    flavorDimensions += "environment"
    productFlavors {
        create("production") {
            dimension = "environment"
            // Only the production flavor is ever release-signed; review stays on debug.
            signingConfig = signingConfigs.getByName(if (frkReleaseSigning) "release" else "debug")
            if (deviceTest) {
                applicationIdSuffix = if (backupProbe) ".backupprobe" else ".devicetest"
                manifestPlaceholders["journalAppLabel"] =
                    if (backupProbe) "Health Journal Backup Probe" else "Health Journal Device Test"
            }
        }
        create("review") {
            dimension = "environment"
            signingConfig = signingConfigs.getByName("debug")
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
    // JVM unit tests for pure Kotlin policy (no device or emulator needed).
    testImplementation("junit:junit:4.13.2")
}

val verifyRxTermsCatalogue by tasks.registering(Exec::class) {
    workingDir(rootProject.projectDir.parentFile)
    commandLine("python3", "tool/rxterms/catalogue.py", "verify")
}
tasks.matching { it.name.startsWith("compileFlutterBuild") }.configureEach {
    dependsOn(verifyRxTermsCatalogue)
}
