# ZoobyZooby

An offline Flutter kitten playroom. Stroke her head, tap her nose, belly or paw, or double-tap to jump. Mute preferences are saved locally. This prototype uses temporary art from the supplied reference sheet and silent audio fallback.

## Build

Use Flutter 3.50.1, an Android SDK with API 35 and 36, and a JDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm,android-arm64
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. It supports 32-bit ARM and 64-bit ARM on Android 7.0 (API 24) or later, including the target configuration for the Samsung Galaxy J7 Max.

[Download the signed Android APK](https://raw.githubusercontent.com/jitarijitbiswas/zoobyzooby/2aca4bd7adfe34f79eddb9a410f24e64200a0b1e/zoobyzooby-j7-max.apk).
