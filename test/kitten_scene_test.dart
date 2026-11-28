import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zoobyzooby/character.dart';
import 'package:zoobyzooby/interaction.dart';

void main() {
  Future<void> show(WidgetTester tester, Reaction? reaction, double progress) {
    return tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 310,
            height: 408,
            child: KittenScene(reaction: reaction, progress: progress),
          ),
        ),
      ),
    );
  }

  testWidgets('lids close independently of the nursery', (tester) async {
    const room = Key('kitten-room');
    const eye = Key('kitten-eye-left');
    await show(tester, null, 0);
    final roomRect = tester.getRect(find.byKey(room));
    expect(find.byKey(eye), findsNothing);
    await show(tester, Reaction.blink, .25);
    final partial = tester.widget<Transform>(find.byKey(eye));
    await show(tester, Reaction.blink, .5);
    final closed = tester.widget<Transform>(find.byKey(eye));
    expect(
      closed.transform.entry(1, 1),
      lessThan(partial.transform.entry(1, 1)),
    );
    expect(tester.getRect(find.byKey(room)), roomRect);
    await show(tester, Reaction.blink, 1);
    expect(find.byKey(eye), findsNothing);
  });

  testWidgets('speech moves the mouth while the paws and nursery stay put', (
    tester,
  ) async {
    const paw = Key('kitten-paw-art');
    const room = Key('kitten-room');
    const mouth = Key('kitten-speaking-mouth');
    final head = find.byKey(const Key('kitten-head'));
    await show(tester, null, 0);
    final roomRect = tester.getRect(find.byKey(room));
    final pawCenter = tester.getCenter(find.byKey(paw));
    final headCenter = tester.getCenter(head);

    await show(tester, Reaction.speak, .5);
    expect(find.byKey(mouth), findsOneWidget);
    expect(tester.getCenter(find.byKey(paw)), pawCenter);
    expect(tester.getRect(find.byKey(room)), roomRect);
    await show(tester, Reaction.jump, .2);
    expect(tester.getCenter(head).dy, lessThan(headCenter.dy));
    expect(tester.getRect(find.byKey(room)), roomRect);
  });
}
