enum Reaction {
  rub(1500),
  sneeze(900),
  tickle(1650),
  speak(2550),
  jump(2150),
  blink(330),
  lookLeft(1000),
  lookRight(1000),
  stretch(1100),
  nap(1500);

  const Reaction(this.milliseconds);
  final int milliseconds;
  bool get isIdle => index >= blink.index;
}

enum Cue { purr, sneeze, hello, tickles, fun, yawn }

extension ReactionSound on Reaction {
  Cue? get cue => switch (this) {
    Reaction.rub => Cue.purr,
    Reaction.sneeze => Cue.sneeze,
    Reaction.tickle => Cue.tickles,
    Reaction.jump => Cue.fun,
    Reaction.speak => Cue.hello,
    Reaction.nap => Cue.yawn,
    _ => null,
  };

  int? get speechMilliseconds => switch (this) {
    Reaction.speak => 1715,
    Reaction.tickle => 845,
    Reaction.jump => 1296,
    _ => null,
  };

  String? get caption => switch (this) {
    Reaction.speak => "Hi! I'm your little kitty.",
    Reaction.tickle => 'That tickles!',
    Reaction.jump => 'Whee! That was fun!',
    _ => null,
  };
}

enum Region { head, nose, belly, paw, outside }

Region regionAt(double x, double y) {
  if (x < .08 || x > .92 || y < .08 || y > .96) return Region.outside;
  if (x >= .30 && x <= .76 && y >= .45 && y <= .63) return Region.nose;
  if (y < .52) return Region.head;
  if (y >= .84 || (y >= .68 && (x < .33 || x > .72))) return Region.paw;
  if (y >= .63) return Region.belly;
  return Region.outside;
}

Reaction? tapReaction(Region region) => switch (region) {
  Region.head => Reaction.blink,
  Region.nose => Reaction.sneeze,
  Region.belly => Reaction.tickle,
  Region.paw => Reaction.speak,
  _ => null,
};

class ReactionEngine {
  Reaction? _active;
  Reaction? get active => _active;
  final _last = <Reaction, Duration>{};

  bool start(Reaction reaction, Duration now, {bool? idle}) {
    if (idle ?? reaction.isIdle) {
      if (_active != null) return false;
    } else {
      final last = _last[reaction];
      if (last != null && now - last < const Duration(milliseconds: 650)) {
        return false;
      }
      _last[reaction] = now;
    }
    _active = reaction;
    return true;
  }

  void reset() => _active = null;
}

abstract interface class KittenAudio {
  Future<void> play(Cue cue);
  Future<void> stop();
}

class SilentAudio implements KittenAudio {
  const SilentAudio();

  @override
  Future<void> play(Cue cue) async {}

  @override
  Future<void> stop() async {}
}
