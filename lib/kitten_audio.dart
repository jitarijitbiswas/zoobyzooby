import 'package:flutter/services.dart';

import 'interaction.dart';

abstract interface class DialogueAudio {
  Future<void> playLine(String id);
}

class AndroidKittenAudio implements KittenAudio, DialogueAudio {
  const AndroidKittenAudio();

  static const _channel = MethodChannel('zoobyzooby/kitten_audio');

  @override
  Future<void> play(Cue cue) => _channel.invokeMethod<void>('play', cue.name);

  @override
  Future<void> playLine(String id) => _channel.invokeMethod<void>('line', id);

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');
}
