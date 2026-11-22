# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Play Core (Deferred Components referenced by Flutter embedding)
-dontwarn com.google.android.play.core.**

# Firebase & Google Play Services
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Desugaring
-dontwarn java.lang.invoke.**
-dontwarn java.lang.constant.**

# Facebook
-keep class com.facebook.** { *; }
-dontwarn com.facebook.**

# Drift / SQLite
-keep class net.sqlcipher.** { *; }
-dontwarn net.sqlcipher.**
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

