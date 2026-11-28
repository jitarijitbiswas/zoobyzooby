import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zoobyzooby/character.dart';
import 'package:zoobyzooby/conversation.dart';
import 'package:zoobyzooby/interaction.dart';
import 'package:zoobyzooby/kitten_audio.dart';
import 'package:zoobyzooby/playroom.dart';

void main() {
  late ConversationBook book;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    book = await ConversationBook.load();
  });

  test('120 distinct voiced lines cover 24 topics and six moods', () {
    final lines = book.lines.toList();
    expect(lines, hasLength(120));
    expect(lines.map((line) => line.id).toSet(), hasLength(120));
    expect(lines.map((line) => line.text).toSet(), hasLength(120));
    expect(
      lines.map((line) => line.id.split('_').first).toSet(),
      hasLength(24),
    );
    expect(lines.map((line) => line.mood).toSet(), VoiceMood.values.toSet());
    for (final line in lines) {
      expect(line.milliseconds, greaterThan(100));
      expect(line.mouthFrames, everyElement(inInclusiveRange(0, 9)));
      expect(line.mouthFrames.any((frame) => frame > 0), isTrue);
      expect(line.mouthAt(line.milliseconds.toDouble()), 0);
    }
  });

  test('messages select a topic, follow-ups rotate, and unknowns clarify', () {
    final session = ConversationSession(book);
    expect(session.reply('Hi!')?.id, 'hello_1');
    expect(session.reply('Hi, tell me a joke!')?.id, 'joke_1');
    expect(session.reply('Another one')?.id, 'joke_2');
    expect(session.reply('I am not happy')?.mood, VoiceMood.gentle);
    expect(session.reply('I am worried about my exam')?.id, 'worry_1');
    expect(session.reply('I feel sleepy')?.mood, VoiceMood.cozy);
    expect(session.reply('Could you jump?')?.id, 'jump_1');
    expect(session.reply('This is a mystery')?.id, 'fallback_1');
    expect(session.reply('  ... '), isNull);
  });

  testWidgets(
    'typed prompt produces the audio, caption, and matching avatar mood',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final audio = _TestAudio();
      await tester.pumpWidget(
        MaterialApp(
          home: Playroom(
            soundEnabled: true,
            saveSound: (_) async {},
            audio: audio,
            conversationBook: book,
          ),
        ),
      );
      await tester.tap(find.text('Talk to Kitty'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(find.byType(TextField), 'I feel sleepy');
      await tester.tap(find.byTooltip('Send to Kitty'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      final scene = tester.widget<KittenScene>(find.byType(KittenScene));
      expect(scene.line?.id, 'sleep_1');
      expect(scene.line?.mood, VoiceMood.cozy);
      expect(find.text(scene.line!.text), findsOneWidget);
      expect(audio.lines, ['sleep_1']);
      expect(tester.takeException(), isNull);
    },
  );
}

class _TestAudio implements KittenAudio, DialogueAudio {
  final lines = <String>[];

  @override
  Future<void> playLine(String id) async => lines.add(id);

  @override
  Future<void> play(Cue cue) async {}

  @override
  Future<void> stop() async {}
}
