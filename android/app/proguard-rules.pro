# ===========================================
# Flutter ProGuard Rules
# ===========================================

# Keep all Flutter classes
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.util.** { *; }

# Flutter Deferred Components (required for R8)
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.PlayStoreDeferredComponentManager { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.DeferredComponentManager { *; }
-keep class io.flutter.app.FlutterPlayStoreSplitApplication { *; }

# Keep all methods that might be called via reflection
-keepclassmembers class io.flutter.embedding.engine.deferredcomponents.DeferredComponentManager {
    public void installDeferredComponent(int, java.lang.String);
    public java.lang.String getDeferredComponentInstallState(int, java.lang.String);
    public void loadAssets(int, java.lang.String);
    public void loadDartLibrary(int, java.lang.String);
    public boolean uninstallDeferredComponent(int, java.lang.String);
    public void destroy();
}

# Suppress warnings for missing Play Store deferred component classes
-dontwarn io.flutter.embedding.engine.deferredcomponents.PlayStoreDeferredComponentManager
-dontwarn com.google.android.play.core.**

# Keep Play Core classes if present
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**

# ===========================================
# Firebase ProGuard Rules
# ===========================================

# Firebase Core
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Firebase Auth
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses

# ===========================================
# Google Mobile Ads (AdMob) ProGuard Rules
# ===========================================

-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }

# ===========================================
# Kotlin Coroutines
# ===========================================

-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory { *; }
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler { *; }
-keepclassmembernames class kotlinx.** { volatile <fields>; }

# ===========================================
# General Android Rules
# ===========================================

# Keep annotations
-keepattributes *Annotation*

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Parcelables
-keep class * implements android.os.Parcelable {
  public static final android.os.Parcelable$Creator *;
}

# Keep Serializables
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ===========================================
# Debug logging (remove in release)
# ===========================================

-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
