# Flutter engine
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Keep your MainActivity (adjust if needed)
-keep class com.flutter.qtloads_sanchalan.MainActivity { *; }

# Only keep Kotlin metadata if it exists
#-if class kotlin.Metadata
#-keep class kotlin.Metadata { *; }

# Support for Kotlin-based libraries (safe even if Kotlin not used directly)
-dontwarn kotlin.**

# Keep all annotations (important for Gson, Retrofit, etc.)
-keepattributes *Annotation*

# Optional: Strip logs in release builds
#-assumenosideeffects class android.util.Log {
#    public static *** d(...);
#    public static *** v(...);
#    public static *** i(...);
#    public static *** w(...);
#    public static *** e(...);
#}
