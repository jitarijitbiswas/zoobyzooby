import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import 'character.dart';
import 'interaction.dart';

class Playroom extends StatefulWidget {
  const Playroom({
    super.key,
    required this.soundEnabled,
    required this.saveSound,
    this.renderer,
    this.audio = const SilentAudio(),
  });

  final bool soundEnabled;
  final Future<void> Function(bool) saveSound;
  final KittenRenderer? renderer;
  final KittenAudio audio;

  @override
  State<Playroom> createState() => _PlayroomState();
}

class _PlayroomState extends State<Playroom>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final _engine = ReactionEngine();
  final _random = Random();
  final _clock = Stopwatch()..start();
  late final AnimationController _motion;
  late final AnimationController _breath;
  late final Listenable _sceneMotion;
  bool _preloaded = false;
  bool _welcomePending = true;
  bool _reduceMotion = false;
  late bool _soundEnabled;
  bool _foreground = true;
  bool _touching = false;
  bool _rubbing = false;
  double _distance = 0;
  Offset? _doubleTap;
  Timer? _idle;

  static const _idleReactions = [
    Reaction.blink,
    Reaction.blink,
    Reaction.lookLeft,
    Reaction.lookRight,
    Reaction.stretch,
    Reaction.nap,
  ];

  @override
  void initState() {
    super.initState();
    _soundEnabled = widget.soundEnabled;
    WidgetsBinding.instance.addObserver(this);
    _motion =
        AnimationController(
          vsync: this,
          animationBehavior: AnimationBehavior.preserve,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(_engine.reset);
            _scheduleIdle();
          }
        });
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1850),
    );
    _sceneMotion = Listenable.merge([_motion, _breath]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _updateBreathing();
    if (_engine.active == null) _scheduleIdle();
  }

  @override
  void didUpdateWidget(covariant Playroom oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateBreathing();
  }

  void _updateBreathing() {
    if (widget.renderer == null && !_preloaded) {
      _preloaded = true;
      for (final part in KittenScene.art) {
        unawaited(
          precacheImage(
            AssetImage(KittenScene.asset(part)),
            context,
            onError: (_, _) {},
          ),
        );
      }
    }
    if (_foreground && !_reduceMotion && widget.renderer == null) {
      if (!_breath.isAnimating) _breath.repeat(reverse: true);
    } else {
      _breath.stop();
    }
  }

  void _scheduleIdle() {
    _idle?.cancel();
    if (!_foreground || _reduceMotion) return;
    final welcome = _welcomePending && widget.renderer == null;
    _idle = Timer(
      Duration(milliseconds: welcome ? 500 : 3100 + _random.nextInt(3400)),
      () => _react(
        welcome
            ? Reaction.wave
            : _idleReactions[_random.nextInt(_idleReactions.length)],
        playSound: !welcome,
        idle: true,
      ),
    );
  }

  void _react(Reaction? reaction, {bool playSound = true, bool idle = false}) {
    if (!_foreground ||
        reaction == null ||
        !_engine.start(reaction, _clock.elapsed, interactive: !idle)) {
      return;
    }
    _welcomePending = false;
    _idle?.cancel();
    if (playSound) unawaited(_play(reaction));
    setState(() {
      _motion.duration = Duration(milliseconds: reaction.milliseconds);
      _motion.forward(from: 0);
    });
  }

  Future<void> _play(Reaction reaction) async {
    try {
      await widget.audio.stop();
      final cue = reaction.cue;
      if (mounted &&
          _foreground &&
          _soundEnabled &&
          cue != null &&
          _engine.active == reaction) {
        await widget.audio.play(cue);
      }
    } catch (_) {
      // Continue playing if a clip is unavailable.
    }
  }

  Future<void> _stopAudio() async {
    try {
      await widget.audio.stop();
    } catch (_) {
      // Audio can be unavailable during a lifecycle transition.
    }
  }

  Future<void> _toggleSound() async {
    setState(() => _soundEnabled = !_soundEnabled);
    if (!_soundEnabled) unawaited(_stopAudio());
    try {
      await widget.saveSound(_soundEnabled);
    } catch (_) {
      // Keep the toggle usable if storage is unavailable.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _updateBreathing();
    if (_foreground) {
      _scheduleIdle();
      return;
    }
    _idle?.cancel();
    _motion.stop();
    setState(() {
      _engine.reset();
      _touching = false;
    });
    unawaited(_stopAudio());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _idle?.cancel();
    _motion.dispose();
    _breath.dispose();
    unawaited(_stopAudio());
    super.dispose();
  }

  Widget _kitten() => LayoutBuilder(
    builder: (context, bounds) {
      Region region(Offset point) =>
          regionAt(point.dx / bounds.maxWidth, point.dy / bounds.maxHeight);
      return Semantics(
        label: 'My Little Kitty',
        customSemanticsActions: {
          const CustomSemanticsAction(label: 'Rub head'): () =>
              _react(Reaction.rub),
          const CustomSemanticsAction(label: 'Tap nose'): () =>
              _react(Reaction.sneeze),
          const CustomSemanticsAction(label: 'Tickle belly'): () =>
              _react(Reaction.tickle),
          const CustomSemanticsAction(label: 'Touch paw'): () =>
              _react(Reaction.wave),
          const CustomSemanticsAction(label: 'Make kitten jump'): () =>
              _react(Reaction.jump),
        },
        child: Listener(
          onPointerDown: (_) => setState(() => _touching = true),
          onPointerUp: (_) => setState(() => _touching = false),
          onPointerCancel: (_) => setState(() => _touching = false),
          child: GestureDetector(
            key: const Key('kitten'),
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onLongPress: () {},
            onTapUp: (event) =>
                _react(tapReaction(region(event.localPosition))),
            onDoubleTapDown: (event) => _doubleTap = event.localPosition,
            onDoubleTap: () {
              final point = _doubleTap;
              if (point != null && region(point) != Region.outside) {
                _react(Reaction.jump);
              }
            },
            onPanStart: (event) {
              _rubbing = region(event.localPosition) == Region.head;
              _distance = 0;
            },
            onPanUpdate: (event) {
              if (!_rubbing) return;
              _distance += event.delta.distance;
              if (_distance >= 12) {
                _rubbing = false;
                _react(Reaction.rub);
              }
            },
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _sceneMotion,
                builder: (_, _) =>
                    widget.renderer?.call(_engine.active, _motion.value) ??
                    KittenScene(
                      reaction: _engine.active,
                      progress: _reduceMotion && _engine.active != null
                          ? .5
                          : _motion.value,
                      breath: _reduceMotion
                          ? 0
                          : Curves.easeInOut.transform(_breath.value),
                    ),
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xfffff8ed), Color(0xfff9e0e4)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.pets_rounded, color: Color(0xff9e4967)),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'ZoobyZooby',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: _soundEnabled ? 'Mute sound' : 'Unmute sound',
                      onPressed: _toggleSound,
                      icon: Icon(
                        _soundEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, bounds) {
                      final width = min(
                        410.0,
                        min(bounds.maxWidth, bounds.maxHeight * .75),
                      );
                      return Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 110),
                          width: width,
                          height: width / .75,
                          decoration: BoxDecoration(
                            color: const Color(0xfff4d8d3),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: _touching
                                  ? const Color(0xffedb1c9)
                                  : Colors.white,
                              width: 4,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x30a55d73),
                                blurRadius: 30,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: _kitten(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'My Little Kitty',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xff512e3c),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Tap or rub her head, tap her nose, belly or paws, or double-tap to jump.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xff684553),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: FilledButton.tonal(
                    onPressed: () => _react(Reaction.wave),
                    child: const Text('Make her wave'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
