# ZoobyZooby

An offline Flutter kitten playroom. Tap **Say hello** or touch a paw to hear the kitten speak in English. Tap or stroke her head, tap her nose, belly or paw, or double-tap to jump. Mute preferences are saved locally. The kitten uses separate head, eye, body, paw and tail layers cut from the supplied artwork. Flutter animates the layers over a fixed nursery, with continuous breathing and touch reactions. Android plays bundled English lines and kitten sounds offline. Use the sound button to mute or unmute them. The English clips were synthesized with [Piper LJSpeech](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ljspeech/medium) from the public-domain LJSpeech dataset.

## Build

Use Flutter 3.50.1, an Android SDK with API 35 and 36, and a JDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm,android-arm64
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. It supports 32-bit ARM and 64-bit ARM on Android 7.0 (API 24) or later, including the target configuration for the Samsung Galaxy J7 Max.

[Download the signed Android APK](https://raw.githubusercontent.com/jitarijitbiswas/zoobyzooby/3c4e314a540f48463db1c2800ea7ae8833d06e3e/zoobyzooby-v0.2.3.apk).
