# Flutter-related rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.** { *; }

# Prevent stripping annotations
-keepattributes *Annotation*

# Prevent obfuscating Flutter's entry points
-keep public class * extends android.app.Application
-keep public class * extends io.flutter.embedding.android.FlutterActivity

# Support libraries (avoid warnings)
-dontwarn android.support.**
-dontwarn androidx.**

# Kotlin Coroutines (ensure coroutine support is retained)
-keep class kotlinx.coroutines.** { *; }

# Lifecycle libraries
-keep class androidx.lifecycle.** { *; }
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}

# Firebase (if used later)
-dontwarn com.google.firebase.**
-keep class com.google.firebase.** { *; }
-keepattributes Signature
-keepattributes InnerClasses

# Flutter deferred components manager (required for Play Core references)
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }

# Play Core library (ensure required classes are retained)
-keep class com.google.android.play.core.** { *; }
-keep interface com.google.android.play.core.** { *; }

# Tasks related to Play Core
-keep class com.google.android.play.core.tasks.** { *; }
-keep interface com.google.android.play.core.tasks.** { *; }

# Prevent code stripping for classes involved in reflection
-keepclassmembers class * {
    *;
}

# Avoid warnings for missing debug info
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
-dontwarn com.google.android.play.core.**

# Apache Tika (pulled in by file_picker / document plugins) — StAX not on Android
-dontwarn javax.xml.stream.**
-dontwarn org.apache.tika.**

# General rules to prevent over-aggressive stripping
-dontshrink
-dontoptimize