import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'interaction.dart';

typedef KittenRenderer = Widget Function(Reaction? reaction, double progress);

Widget prototypeKitten(Reaction? reaction, double progress) {
  final arc = math.sin(math.pi * progress);
  final shake = math.sin(math.pi * 8 * progress) * arc;
  final angle = switch (reaction) {
    Reaction.sneeze => .075 * shake,
    Reaction.tickle || Reaction.wave => .045 * shake,
    Reaction.lookLeft => -.045 * arc,
    Reaction.lookRight => .045 * arc,
    _ => 0.0,
  };
  final scale = switch (reaction) {
    Reaction.rub => 1 + .075 * arc,
    Reaction.stretch => 1 + .055 * arc,
    _ => 1.0,
  };
  final offset = switch (reaction) {
    Reaction.jump => -36 * arc,
    Reaction.rub => 8 * arc,
    _ => 0.0,
  };
  final pose = reaction == Reaction.blink && (progress < .25 || progress > .75)
      ? 'happy'
      : reaction?.pose ?? 'happy';
  return Transform.translate(
    offset: Offset(0, offset),
    child: Transform.rotate(
      angle: angle,
      child: Transform.scale(
        scale: scale,
        child: AnimatedSwitcher(
          duration: Duration(
            milliseconds: reaction == Reaction.blink ? 65 : 145,
          ),
          child: Transform.flip(
            key: ValueKey((pose, reaction == Reaction.lookLeft)),
            flipX: reaction == Reaction.lookLeft,
            child: Image.asset(
              'assets/$pose.webp',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  const Center(child: Icon(Icons.pets, size: 70)),
            ),
          ),
        ),
      ),
    ),
  );
}
