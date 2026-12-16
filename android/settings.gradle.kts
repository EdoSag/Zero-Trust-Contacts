pluginManagement {
  val flutterSdkPath =
      run {
          val properties = java.util.Properties()
          file("local.properties").inputStream().use { properties.load(it) }
          val flutterSdkPath = properties.getProperty("flutter.sdk")
          require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
          flutterSdkPath
      }

  includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

  repositories {
      google()
      mavenCentral()
      gradlePluginPortal()
  }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // AGP 9.1 and Kotlin 2.3 (as ZT Calendar, Notes and Quests): the core's
    // reminders (flutter_local_notifications 23, androidx.core 1.19) need them.
    id("com.android.application") version "9.1.0" apply false
    id("org.jetbrains.kotlin.android") version "2.3.20" apply false
    
}

include(":app")

