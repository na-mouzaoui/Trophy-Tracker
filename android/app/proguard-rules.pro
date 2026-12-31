# ML Kit instancie ses composants par réflexion : il faut conserver les
# classes et constructeurs des modules de traduction, sinon le plugin échoue
# dans les builds release minifiés.
-keep class com.google.mlkit.** { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }
-keep class com.google.firebase.components.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.firebase.**
