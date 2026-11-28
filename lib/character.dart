import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'conversation.dart';
import 'interaction.dart';

typedef KittenRenderer = Widget Function(Reaction? reaction, double progress);

/// The nursery and each movable part share the same source-art coordinates.
class KittenScene extends StatelessWidget {
  const KittenScene({
    super.key,
    required this.reaction,
    required this.progress,
    this.breath = 0,
    this.line,
  });

  static const art = [
    'room',
    'tail',
    'body',
    'paw',
    'head-open',
    'eye-fur',
    'eye-left',
    'eye-right',
  ];
  static String asset(String part) => 'assets/rig/$part.webp';

  final Reaction? reaction;
  final double progress;
  final double breath;
  final ConversationLine? line;

  @override
  Widget build(BuildContext context) {
    final arc = math.sin(math.pi * progress);
    final shake = math.sin(math.pi * 8 * progress) * arc;
    final mood = line?.mood;
    final blink = switch (reaction) {
      Reaction.blink => math.pow(arc, .8).toDouble(),
      Reaction.rub || Reaction.nap => (arc * 2.5).clamp(0.0, 1.0),
      Reaction.sneeze => (arc * 1.6).clamp(0.0, 1.0),
      _ => switch (mood) {
        VoiceMood.cozy => .66 * arc,
        VoiceMood.gentle || VoiceMood.calm => .20 * arc,
        _ => 0.0,
      },
    };
    final gaze = switch (reaction) {
      Reaction.lookLeft => -arc,
      Reaction.lookRight => arc,
      _ => mood == VoiceMood.curious ? .55 * arc : 0.0,
    };
    final tilt = switch (reaction) {
      Reaction.rub => -.095 * arc,
      Reaction.sneeze => .08 * shake,
      Reaction.tickle => .04 * shake,
      Reaction.lookLeft || Reaction.lookRight => .095 * gaze,
      Reaction.speak => switch (mood) {
        VoiceMood.curious => .14 * arc,
        VoiceMood.gentle => -.08 * arc,
        VoiceMood.cozy => .09 * arc,
        VoiceMood.playful => .085 * math.sin(progress * 4 * math.pi) * arc,
        VoiceMood.cheerful => -.060 * arc,
        _ => -.028 * arc,
      },
      _ => 0.0,
    };
    final clipDuration = reaction?.speechMilliseconds;
    final elapsed =
        progress * (line?.displayMilliseconds ?? reaction?.milliseconds ?? 0);
    final speaking = clipDuration == null
        ? 0.0
        : (elapsed / clipDuration).clamp(0.0, 1.0);
    final mouth =
        line?.mouthAt(elapsed) ??
        math.sin(speaking * math.pi) *
            (.20 + .80 * math.sin(speaking * math.pi * 9).abs());
    final tickle = reaction == Reaction.tickle ? shake : 0.0;
    final jump = reaction == Reaction.jump
        ? math.sin(math.pi * math.min(1.0, elapsed / 900))
        : 0.0;
    final stretch = reaction == Reaction.stretch ? arc : 0.0;
    final bounce = reaction == Reaction.jump
        ? 0.0
        : switch (mood) {
            VoiceMood.playful =>
              .040 * math.sin(progress * 2 * math.pi).abs() * arc,
            VoiceMood.cheerful =>
              .023 * math.sin(progress * 2 * math.pi).abs() * arc,
            _ => 0.0,
          };

    return LayoutBuilder(
      builder: (context, bounds) {
        final width = bounds.maxWidth;
        final height = bounds.maxHeight;
        final bodySize = 1 + .027 * breath + .035 * stretch;
        return Stack(
          fit: StackFit.expand,
          children: [
            const _Art('room', key: Key('kitten-room')),
            Transform.translate(
              offset: Offset(
                width * .018 * tickle,
                height * (-.062 * jump - bounce),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Transform.rotate(
                    key: const Key('kitten-tail'),
                    angle: -.025 + .05 * breath + .07 * tickle + bounce * 3,
                    alignment: const Alignment(-.44, .70),
                    child: const _Art('tail'),
                  ),
                  Transform.scale(
                    scaleX: 1,
                    scaleY: bodySize,
                    alignment: Alignment.bottomCenter,
                    child: const _Art('body'),
                  ),
                  const _Art('paw', key: Key('kitten-paw-art')),
                  Transform.translate(
                    offset: Offset(
                      width * .023 * gaze,
                      height * (-.018 * breath - .014 * stretch),
                    ),
                    child: Transform.rotate(
                      key: const Key('kitten-head'),
                      angle: tilt,
                      alignment: const Alignment(.12, .27),
                      child: _Face(
                        blink: blink,
                        gaze: gaze,
                        mouth: mouth,
                        width: width,
                        height: height,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({
    required this.blink,
    required this.gaze,
    required this.mouth,
    required this.width,
    required this.height,
  });
  final double blink;
  final double gaze;
  final double mouth;
  final double width;
  final double height;

  Widget _eye(String side, Rect box) => Positioned(
    left: width * (box.left + 5 * gaze) / 620,
    top: height * box.top / 816,
    width: width * box.width / 620,
    height: height * box.height / 816,
    child: Opacity(
      opacity: (1 - (blink - .72) / .28).clamp(0.0, 1.0),
      child: Transform.scale(
        key: ValueKey('kitten-eye-$side'),
        scaleX: 1,
        scaleY: 1 - .93 * blink,
        child: _Art('eye-$side'),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const _Art('head-open'),
      if (mouth > .01)
        CustomPaint(
          key: const Key('kitten-speaking-mouth'),
          painter: _SpeakingMouth(mouth),
        ),
      if (blink > .001 || gaze.abs() > .001) ...[
        const _Art('eye-fur'),
        _eye('left', const Rect.fromLTRB(150, 262, 314, 416)),
        _eye('right', const Rect.fromLTRB(368, 245, 525, 392)),
        if (blink > .65)
          CustomPaint(painter: _Lids(((blink - .65) / .35).clamp(0.0, 1.0))),
      ],
    ],
  );
}

class _SpeakingMouth extends CustomPainter {
  const _SpeakingMouth(this.openness);
  final double openness;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 620, size.height / 816);
    final mouth = Rect.fromCenter(
      center: Offset(351, 415 + 4 * openness),
      width: 30 + 15 * openness,
      height: 23 * openness,
    );
    canvas.drawOval(mouth, Paint()..color = const Color(0xff66322d));
    if (openness > .45) {
      final tongue = Rect.fromCenter(
        center: Offset(351, mouth.bottom - 4),
        width: 21,
        height: 7,
      );
      canvas.drawOval(tongue, Paint()..color = const Color(0xffe38f88));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpeakingMouth oldDelegate) =>
      oldDelegate.openness != openness;
}

class _Lids extends CustomPainter {
  const _Lids(this.opacity);
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 620, size.height / 816);
    final paint = Paint()
      ..color = const Color(0xff5c3028).withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    final lids = Path()
      ..moveTo(174, 337)
      ..cubicTo(207, 370, 262, 375, 294, 341)
      ..moveTo(389, 321)
      ..cubicTo(419, 350, 472, 350, 500, 311);
    canvas.drawPath(lids, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Lids oldDelegate) => oldDelegate.opacity != opacity;
}

class _Art extends StatelessWidget {
  const _Art(this.part, {super.key});
  final String part;

  @override
  Widget build(BuildContext context) => Image.asset(
    KittenScene.asset(part),
    fit: BoxFit.fill,
    filterQuality: FilterQuality.low,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => part == 'room'
        ? Image.asset(
            'assets/happy.webp',
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          )
        : const SizedBox.expand(),
  );
}
