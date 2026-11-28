# ZoobyZooby

An offline Flutter kitten playroom. Stroke her head, tap her nose, belly or paw, or double-tap to jump. Mute preferences are saved locally. This prototype uses temporary art from the supplied reference sheet and silent audio fallback.

## Build

Use Flutter 3.50.1, an Android SDK with API 35 and 36, and a JDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --split-per-abi --target-platform android-arm64
```

The APK is generated at `build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk`. It targets ARM64 devices on Android 7.0 or newer.

[Download the signed Android APK](https://raw.githubusercontent.com/jitarijitbiswas/zoobyzooby/00b98cbad8564f86cd4cac768dd9450259f739c2/app-arm64-v8a-debug.apk).
