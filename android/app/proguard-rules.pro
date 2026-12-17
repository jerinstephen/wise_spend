# Flutter & Dart VM entrypoints
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# App components, SMS receivers, and Home Widgets
-keep class com.example.wise_spend.MainActivity { *; }
-keep class com.example.wise_spend.sms.** { *; }
-keep class com.example.wise_spend.widget.** { *; }

# WorkManager, Biometrics, Secure Storage, & SQLite native bindings
-keep class dev.fluttercommunity.workmanager.** { *; }
-keep class androidx.work.** { *; }
-keep class androidx.biometric.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.google.crypto.tink.** { *; }
-keep class net.zetetic.** { *; }
-dontwarn com.google.crypto.tink.**
-dontwarn androidx.work.**
-dontwarn org.codehaus.mojo.animal_sniffer.IgnoreJRERequirement
