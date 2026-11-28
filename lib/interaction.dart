enum Reaction {
  rub('affectionate', 1500),
  sneeze('surprised', 900),
  tickle('playful', 1100),
  wave('wave', 1100),
  jump('excited', 900),
  blink('affectionate', 330),
  lookLeft('curious', 1000),
  lookRight('curious', 1000),
  stretch('happy', 1100),
  nap('sleepy', 1500);

  const Reaction(this.pose, this.milliseconds);
  final String pose;
  final int milliseconds;
  bool get isIdle => index >= blink.index;
}

enum Cue { purr, sneeze, playfulMeow, happyMeow, yawn }

extension ReactionSound on Reaction {
  Cue? get cue => switch (this) {
    Reaction.rub => Cue.purr,
    Reaction.sneeze => Cue.sneeze,
    Reaction.tickle || Reaction.jump => Cue.playfulMeow,
    Reaction.wave => Cue.happyMeow,
    Reaction.nap => Cue.yawn,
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
  Region.nose => Reaction.sneeze,
  Region.belly => Reaction.tickle,
  Region.paw => Reaction.wave,
  _ => null,
};

class ReactionEngine {
  Reaction? _active;
  Reaction? get active => _active;
  final _last = <Reaction, Duration>{};

  bool start(Reaction reaction, Duration now) {
    if (reaction.isIdle && _active != null) return false;
    final last = _last[reaction];
    if (last != null && now - last < const Duration(milliseconds: 650)) {
      return false;
    }
    _last[reaction] = now;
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
