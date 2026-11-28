import 'package:flutter/services.dart';

import 'interaction.dart';

class AndroidKittenAudio implements KittenAudio {
  const AndroidKittenAudio();

  static const _channel = MethodChannel('zoobyzooby/kitten_audio');

  @override
  Future<void> play(Cue cue) => _channel.invokeMethod<void>('play', cue.name);

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');
}
