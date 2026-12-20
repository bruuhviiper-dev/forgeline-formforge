# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn com.google.android.play.core.**

# Syncfusion PDF / Viewer
-keep class com.syncfusion.** { *; }
-dontwarn com.syncfusion.**

# Google Play Billing (in_app_purchase)
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**

# File Picker
-keep class com.mr.flutter.plugin.filepicker.** { *; }

# Open File
-keep class com.crazecoder.openfile.** { *; }

# Share Plus
-keep class dev.fluttercommunity.plus.share.** { *; }

# SQLite (sqflite)
-keep class io.flutter.plugins.sqflite.** { *; }

# General Android
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception

# Reduce R8 memory: keep ads SDK classes to avoid deep analysis
-keep class com.google.ads.** { *; }
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**
-dontwarn com.google.ads.**