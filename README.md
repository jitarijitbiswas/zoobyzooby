# ZoobyZooby

An offline Flutter kitten playroom. Select **Talk to Kitty** and type a short English message. Kitty chooses from 120 recorded replies across 24 supported topics. Try a joke, a story, a topic like animals or space, or a feeling like tired or excited. **Another one** continues the last matched topic. Messages are matched locally and are kept only long enough to pick a reply. The app does not request microphone access.

The avatar changes its gaze, head angle, eyelids, and bounce to match the reply. Mouth movement follows the voice clip. Tap **Say hello** or touch a paw for a greeting. The speaker control mutes or unmutes English speech and kitten sounds on Android.

The English clips were synthesized with [Piper LJSpeech](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ljspeech/medium) from the public-domain LJSpeech dataset.

## Build

Use Flutter 3.50.1, an Android SDK with API 35 and 36, and a JDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm,android-arm64
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. It supports 32-bit ARM and 64-bit ARM on Android 7.0 (API 24) or later, including the target configuration for the Samsung Galaxy J7 Max.

[Download the signed Android APK](https://raw.githubusercontent.com/jitarijitbiswas/zoobyzooby/f8352f8e3e70015058716d1fab7367dce9752804/zoobyzooby-v0.3.0.apk).
