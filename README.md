# ZoobyZooby

An offline Flutter kitten playroom. Watch the welcome wave, or tap **Make her wave** to try the animation again. Tap or stroke her head, tap her nose, belly or paw, or double-tap to jump. Mute preferences are saved locally. The kitten uses separate head, eye, body, paw and tail layers cut from the supplied artwork. Flutter animates the layers over a fixed nursery, with continuous breathing and touch reactions. Audio uses the silent fallback.

## Build

Use Flutter 3.50.1, an Android SDK with API 35 and 36, and a JDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm,android-arm64
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. It supports 32-bit ARM and 64-bit ARM on Android 7.0 (API 24) or later, including the target configuration for the Samsung Galaxy J7 Max.

[Download the signed Android APK](https://raw.githubusercontent.com/jitarijitbiswas/zoobyzooby/07b91bae0af0cda477a62d9f2e3f3dccd56d4715/zoobyzooby-v0.2.1.apk).
