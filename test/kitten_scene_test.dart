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

  testWidgets('paw waves and the kitten jumps inside the fixed room', (
    tester,
  ) async {
    const paw = Key('kitten-paw-art');
    const pawTransform = Key('kitten-paw');
    const head = Key('kitten-head');
    const room = Key('kitten-room');
    await show(tester, null, 0);
    Offset pawTip() => tester
        .renderObject<RenderBox>(find.byKey(paw))
        .localToGlobal(const Offset(148, 390));
    final restPaw = pawTip();
    final restHead = tester.getCenter(find.byKey(head));
    final roomRect = tester.getRect(find.byKey(room));
    await show(tester, Reaction.wave, .29);
    final firstSwing = tester
        .widget<Transform>(find.byKey(pawTransform))
        .transform
        .entry(0, 0);
    expect(pawTip().dy, lessThan(restPaw.dy - 40));
    await show(tester, Reaction.wave, .43);
    final secondSwing = tester
        .widget<Transform>(find.byKey(pawTransform))
        .transform
        .entry(0, 0);
    expect((firstSwing - secondSwing).abs(), greaterThan(.2));
    expect(pawTip().dy, lessThan(restPaw.dy - 40));
    await show(tester, Reaction.wave, 1);
    expect(pawTip(), restPaw);
    expect(tester.getRect(find.byKey(room)), roomRect);
    await show(tester, Reaction.jump, .5);
    expect(tester.getCenter(find.byKey(head)).dy, lessThan(restHead.dy));
    expect(tester.getRect(find.byKey(room)), roomRect);
  });
}
