# HomeVault R8 / ProGuard rules.
#
# Philosophy: keep ONLY what reflection / native-bridge code needs. Most Flutter
# plugins ship their own consumer rules, and Drift / googleapis / google_sign_in
# are pure Dart on our side (no Java reflection), so they need nothing here.
# We add defensive `-dontwarn` rules for transitive Java deps that R8 may flag.

# ---------------------------------------------------------------------------
# Flutter engine / embedding (kept by the Flutter Gradle plugin, but harmless).
# ---------------------------------------------------------------------------
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**

# ---------------------------------------------------------------------------
# flutter_secure_storage -> androidx.security.crypto -> Google Tink.
# Tink references optional providers/protos that R8 warns about under shrinking.
# ---------------------------------------------------------------------------
-keep class androidx.security.crypto.** { *; }
-dontwarn com.google.crypto.tink.**
-keep class com.google.crypto.tink.** { *; }

# ---------------------------------------------------------------------------
# local_auth (biometric) — AndroidX biometric is kept by its consumer rules;
# silence optional API warnings just in case.
# ---------------------------------------------------------------------------
-dontwarn androidx.biometric.**

# ---------------------------------------------------------------------------
# workmanager + AndroidX WorkManager. The native side instantiates the
# WorkerFactory / Worker via reflection; AndroidX ships consumer rules, but keep
# our entry path defensively.
# ---------------------------------------------------------------------------
-keep class androidx.work.** { *; }
-dontwarn androidx.work.**
-keep class be.tramckrijte.workmanager.** { *; }

# ---------------------------------------------------------------------------
# Google Sign-In / Play Services auth. Consumer rules exist; add dontwarn for
# optional classes that may be absent at shrink time.
# ---------------------------------------------------------------------------
-dontwarn com.google.android.gms.**
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.** { *; }

# ---------------------------------------------------------------------------
# Keep annotations and generic signatures (needed by some reflective libs and
# for readable crash traces). Standard, low-cost.
# ---------------------------------------------------------------------------
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses,EnclosingMethod

# ---------------------------------------------------------------------------
# Misc transitive warnings (annotation processors / optional deps) that are not
# present at runtime and are safe to ignore.
# ---------------------------------------------------------------------------
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**
