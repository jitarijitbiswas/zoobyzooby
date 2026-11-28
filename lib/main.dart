import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'conversation.dart';
import 'interaction.dart';
import 'kitten_audio.dart';
import 'playroom.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = SharedPreferencesAsync();
  var enabled = true;
  try {
    enabled = await prefs.getBool('soundEnabled') ?? true;
  } catch (_) {
    // Use the default when local storage is unavailable.
  }
  ConversationBook? book;
  try {
    book = await ConversationBook.load();
  } catch (_) {
    // The touch-only playroom remains available if the conversation pack is missing.
  }
  runApp(
    MaterialApp(
      title: 'ZoobyZooby',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff9e4967)),
      ),
      home: Playroom(
        soundEnabled: enabled,
        conversationBook: book,
        audio: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? const AndroidKittenAudio()
            : const SilentAudio(),
        saveSound: (value) => prefs.setBool('soundEnabled', value),
      ),
    ),
  );
}
