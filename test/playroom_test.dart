import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zoobyzooby/interaction.dart';
import 'package:zoobyzooby/playroom.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    Future<void> Function(bool)? save,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Playroom(
          soundEnabled: true,
          saveSound: save ?? (_) async {},
          renderer: (reaction, _) => ColoredBox(
            color: Colors.pink,
            child: Text(reaction?.name ?? 'rest'),
          ),
        ),
      ),
    );
  }

  Offset point(WidgetTester tester, Offset normalized) {
    final bounds = tester.getRect(find.byKey(const Key('kitten')));
    return bounds.topLeft +
        Offset(bounds.width * normalized.dx, bounds.height * normalized.dy);
  }

  for (final (position, reaction) in [
    (const Offset(.5, .55), Reaction.sneeze),
    (const Offset(.5, .74), Reaction.tickle),
    (const Offset(.25, .88), Reaction.speak),
  ]) {
    testWidgets('tap triggers ${reaction.name}', (tester) async {
      await open(tester);
      await tester.tapAt(point(tester, position));
      await tester.pump(const Duration(milliseconds: 310));
      expect(find.text(reaction.name), findsOneWidget);
    });
  }

  testWidgets('head stroke triggers rub', (tester) async {
    await open(tester);
    await tester.dragFrom(
      point(tester, const Offset(.3, .28)),
      const Offset(95, 0),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('rub'), findsOneWidget);
  });

  testWidgets('double tap takes precedence over nose tap', (tester) async {
    await open(tester);
    final nose = point(tester, const Offset(.5, .55));
    await tester.tapAt(nose);
    await tester.pump(const Duration(milliseconds: 65));
    await tester.tapAt(nose);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('jump'), findsOneWidget);
    expect(find.text('sneeze'), findsNothing);
  });

  testWidgets('mute invokes the local save callback', (tester) async {
    final values = <bool>[];
    await open(tester, save: (value) async => values.add(value));
    await tester.tap(find.byTooltip('Mute sound'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Unmute sound'), findsOneWidget);
    expect(values, [false]);
  });

  test('touch interrupts idle and repeated reactions cool down', () {
    final engine = ReactionEngine();
    expect(engine.start(Reaction.lookLeft, Duration.zero), true);
    expect(engine.start(Reaction.rub, const Duration(milliseconds: 100)), true);
    expect(
      engine.start(Reaction.blink, const Duration(milliseconds: 200)),
      false,
    );
    expect(
      engine.start(Reaction.rub, const Duration(milliseconds: 300)),
      false,
    );
    engine.reset();
    expect(engine.start(Reaction.rub, const Duration(milliseconds: 800)), true);
  });
}
