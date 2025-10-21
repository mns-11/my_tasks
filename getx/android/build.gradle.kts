// settings.gradle.kts

pluginManagement {
    // تحديد الريبوزيتوريز (المستودعات) اللازمة لتحميل المكونات الإضافية
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal() // يفضّل إضافتها للـ plugins الأخرى
    }
}

// تعريف الريبوزيتوريز للمشاريع نفسها
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        google()
        mavenCentral()
    }
}

// هذه الكتلة لإضافة اعتمادية الـ Android Gradle Plugin (AGP)
// وهي الطريقة الحديثة والمفضّلة لتجنب استخدام buildscript
plugins {
    id("com.android.application") version "8.6.0" apply false
    id("com.android.library") version "8.6.0" apply false
    // أضف أي plugins أخرى هنا
}

rootProject.name = "MyProjectName"
// تضمين المشاريع الفرعية (مثال: إذا كان لديك مجلد app)
// include(":app")