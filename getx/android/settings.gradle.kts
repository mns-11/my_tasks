// settings.gradle.kts

pluginManagement {
    // 1. تحديد مسار Flutter SDK
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            // قراءة ملف local.properties للحصول على مسار Flutter SDK
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            // التحقق من أن المسار موجود
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    // 2. استيراد (Include) أدوات بناء Flutter
    // هذا يتيح الوصول إلى مهام Gradle الخاصة بـ Flutter
    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    // 3. مستودعات المكونات الإضافية (Plugin Repositories)
    // لتحديد من أين سيتم تحميل الـ Plugins (مثل Android و Kotlin و Flutter)
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// 4. تحديد مستودعات الاعتماديات للمشاريع
dependencyResolutionManagement {
    // يفضل استخدام المستودعات المعرفة في settings.gradle.kts
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        google()
        mavenCentral()
    }
}

// 5. تعريف المكونات الإضافية (Plugins)
// يتم تحديد إصداراتها هنا واستخدامها لاحقاً في build.gradle.kts
plugins {
    // المكوّن الإضافي لتحميل plugins Flutter
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // المكوّن الإضافي لنظام Android (تطبيق)
    id("com.android.application") version "8.9.1" apply false
    // المكوّن الإضافي للغة Kotlin
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

// 6. إدراج المشاريع
// إدراج المشروع الفرعي الرئيسي الخاص بملفات الأندرويد الأصلية
include(":app")