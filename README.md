# ZoobyZooby

An offline Flutter kitten playroom. Watch the welcome wave, or tap **Make her wave** to try the animation again. Tap or stroke her head, tap her nose, belly or paw, or double-tap to jump. Mute preferences are saved locally. The kitten uses separate head, eye, body, paw and tail layers cut from the supplied artwork. Flutter animates the layers over a fixed nursery, with continuous breathing and touch reactions. Android plays bundled, synthesized kitten sounds offline. Use the sound button to mute or unmute them.

## Build

Use Flutter 3.50.1, an Android SDK with API 35 and 36, and a JDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm,android-arm64
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. It supports 32-bit ARM and 64-bit ARM on Android 7.0 (API 24) or later, including the target configuration for the Samsung Galaxy J7 Max.

[Download the signed Android APK](https://raw.githubusercontent.com/jitarijitbiswas/zoobyzooby/b3320b12d966a536bb3258c41c2236a6433947ae/zoobyzooby-v0.2.2.apk).
