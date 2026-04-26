# ===== ML Kit Text Recognition =====
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.common.sdkinternal.** { *; }
-keep class com.google.mlkit.vision.text.chinese.** { *; }
-keep class com.google.mlkit.vision.text.devanagari.** { *; }
-keep class com.google.mlkit.vision.text.japanese.** { *; }
-keep class com.google.mlkit.vision.text.korean.** { *; }

# ===== Gson / TypeToken (CRITICAL) =====
-keepattributes Signature,InnerClasses,EnclosingMethod
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

# ===== Flutter Local Notifications =====
-keep class com.dexterous.flutterlocalnotifications.** { *; }
# ===== Alarm & Notification safety =====
-keep class android.app.AlarmManager { *; }
-keep class android.app.PendingIntent { *; }
-keep class com.google.android.gms.common.** { *; }
-dontwarn com.google.android.gms.**
