import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zoobyzooby/character.dart';
import 'package:zoobyzooby/interaction.dart';
import 'package:zoobyzooby/playroom.dart';

void main() {
  final scene = find.byType(KittenScene);

  Future<void> launch(
    WidgetTester tester, {
    bool reduceMotion = false,
    KittenAudio audio = const SilentAudio(),
    bool soundEnabled = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: Playroom(
          soundEnabled: soundEnabled,
          audio: audio,
          saveSound: (_) async {},
        ),
      ),
    );
  }

  testWidgets('real playroom waves on launch and blinks on a head tap', (
    tester,
  ) async {
    await launch(tester);
    await tester.pump(const Duration(milliseconds: 505));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<KittenScene>(scene).breath, greaterThan(0));
    expect(tester.widget<KittenScene>(scene).reaction, Reaction.wave);
    expect(tester.widget<KittenScene>(scene).progress, greaterThan(0));

    final bounds = tester.getRect(find.byKey(const Key('kitten')));
    await tester.tapAt(
      bounds.topLeft + Offset(bounds.width * .5, bounds.height * .27),
    );
    await tester.pump(const Duration(milliseconds: 310));
    expect(tester.widget<KittenScene>(scene).reaction, Reaction.blink);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wave button shows a steady response when motion is reduced', (
    tester,
  ) async {
    await launch(tester, reduceMotion: true);
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.widget<KittenScene>(scene).reaction, isNull);
    expect(tester.widget<KittenScene>(scene).breath, 0);

    await tester.tap(find.text('Make her wave'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    final waving = tester.widget<KittenScene>(scene);
    expect(waving.reaction, Reaction.wave);
    expect(waving.progress, .5);
    await tester.pump(const Duration(milliseconds: 1300));
    expect(tester.widget<KittenScene>(scene).reaction, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'user can replay the welcome wave with sound and mute stops playback',
    (tester) async {
      final audio = _RecordingAudio();
      await launch(tester, audio: audio, soundEnabled: true);
      await tester.pump(const Duration(milliseconds: 505));
      expect(tester.widget<KittenScene>(scene).reaction, Reaction.wave);
      expect(audio.played, isEmpty);
      await tester.tap(find.text('Make her wave'));
      await tester.pump();
      expect(audio.played, [Cue.happyMeow]);
      await tester.tap(find.byTooltip('Mute sound'));
      await tester.pump();
      expect(audio.stopped, greaterThanOrEqualTo(2));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.tap(find.text('Make her wave'));
      await tester.pump();
      expect(audio.played, [Cue.happyMeow]);
    },
  );
}

class _RecordingAudio implements KittenAudio {
  final played = <Cue>[];
  int stopped = 0;

  @override
  Future<void> play(Cue cue) async => played.add(cue);

  @override
  Future<void> stop() async => stopped++;
}
