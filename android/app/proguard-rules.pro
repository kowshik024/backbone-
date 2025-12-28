# === Razorpay-specific fix ===

# Prevent R8 from crashing on missing annotations
-dontwarn proguard.annotation.Keep
-dontwarn proguard.annotation.KeepClassMembers

# Create dummy rules to stop R8 errors
-keep class proguard.annotation.Keep { *; }
-keep class proguard.annotation.KeepClassMembers { *; }

# Keep all Razorpay SDK classes
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**
