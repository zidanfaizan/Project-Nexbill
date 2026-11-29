# Keep rules for flutter_local_notifications + Gson (prevents R8 TypeToken crash in release APK)
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn com.google.errorprone.annotations.**
