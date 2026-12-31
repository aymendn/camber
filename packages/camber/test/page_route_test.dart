import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const ValueKey<String> _first = ValueKey('first');
const ValueKey<String> _second = ValueKey('second');

void main() {
  Future<void> open(
    WidgetTester tester, {
    CTransition transition = CTransition.slide,
    TextDirection direction = TextDirection.ltr,
    bool canPop = true,
    bool still = false,
  }) async {
    await pumpPage(
      tester,
      const ColoredBox(key: _first, color: red, child: SizedBox.expand()),
      direction: direction,
      still: still,
    );
    Navigator.push(
      page,
      CPageRoute<void>(
        transition: transition,
        builder: (context) => PopScope(
          canPop: canPop,
          child: const ColoredBox(
            key: _second,
            color: Color(0xFFFFFFFF),
            child: SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  double left(WidgetTester tester, Key key) =>
      tester.getTopLeft(find.byKey(key, skipOffstage: false)).dx;

  const ios = TargetPlatformVariant({TargetPlatform.iOS});

  testWidgets('slides over the previous page', (tester) async {
    await open(tester, transition: CTransition.adaptive);
    expect(left(tester, _second), 400);
    await tester.pump(const Duration(milliseconds: 100));
    expect(left(tester, _second), inExclusiveRange(0, 400));
    expect(left(tester, _first), inExclusiveRange(-120, 0));
    await tester.pumpAndSettle();
    expect(left(tester, _second), 0);
    Navigator.pop(tester.element(find.byKey(_second)));
    await tester.pumpAndSettle();
    expect(find.byKey(_second), findsNothing);
    expect(left(tester, _first), 0);
  }, variant: ios);

  for (final direction in TextDirection.values) {
    testWidgets('swipes back from the edge, ${direction.name}', (tester) async {
      final sign = direction == TextDirection.ltr ? 1.0 : -1.0;
      final edge = Offset(direction == TextDirection.ltr ? 5 : 395, 400);
      await open(tester, direction: direction);
      await tester.pumpAndSettle();

      // Not far enough.
      var gesture = await tester.startGesture(edge);
      await gesture.moveBy(Offset(30 * sign, 0));
      await gesture.moveBy(Offset(100 * sign, 0));
      await tester.pump();
      expect(left(tester, _second) * sign, moreOrLessEquals(130));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(left(tester, _second), 0);

      // Far enough.
      gesture = await tester.startGesture(edge);
      await gesture.moveBy(Offset(30 * sign, 0));
      await gesture.moveBy(Offset(250 * sign, 0));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pump();
      expect(left(tester, _second) * sign, greaterThan(200));
      await tester.pumpAndSettle();
      expect(find.byKey(_second), findsNothing);
      expect(Navigator.of(page).userGestureInProgress, isFalse);
    });
  }

  testWidgets('a quick swipe is enough', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await tester.flingFrom(const Offset(5, 400), const Offset(120, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byKey(_second), findsNothing);
  });

  testWidgets('does not swipe elsewhere, or when the page says no', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();
    await tester.flingFrom(const Offset(100, 400), const Offset(250, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byKey(_second), findsOneWidget);

    await open(tester, canPop: false);
    await tester.pumpAndSettle();
    await tester.flingFrom(const Offset(5, 400), const Offset(250, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byKey(_second), findsWidgets);
  });

  testWidgets('survives being removed during a swipe', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(const Offset(5, 400));
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(100, 0));
    Navigator.pop(tester.element(find.byKey(_second)));
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byKey(_second), findsNothing);
    expect(Navigator.of(page).userGestureInProgress, isFalse);
  });

  testWidgets('sheets leave the page in place', (tester) async {
    await pumpPage(tester, const SizedBox.expand(key: _first));
    unawaited(CSheet.show<void>(page, builder: (_) => const SizedBox()));
    await tester.pumpAndSettle();
    expect(left(tester, _first), 0);
  }, variant: ios);

  testWidgets('follows the back gesture of Android', (tester) async {
    Future<void> send(String method, [double? progress]) =>
        tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/backgesture',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(
              method,
              progress == null
                  ? null
                  : {
                      'touchOffset': [5.0, 300.0],
                      'progress': progress,
                      'swipeEdge': 0,
                    },
            ),
          ),
          (_) {},
        );

    await open(tester, transition: CTransition.adaptive);
    await tester.pumpAndSettle();
    expect(left(tester, _second), 0);
    await send('startBackGesture', 0);
    await send('updateBackGestureProgress', .5);
    await tester.pumpAndSettle();
    expect(left(tester, _second), greaterThan(10));
    await send('cancelBackGesture');
    await tester.pumpAndSettle();
    expect(left(tester, _second), 0);

    await send('startBackGesture', 0);
    await send('updateBackGestureProgress', .5);
    await send('commitBackGesture');
    await tester.pumpAndSettle();
    expect(find.byKey(_second), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('only fades with reduced motion', (tester) async {
    await open(tester, still: true);
    await tester.pump(const Duration(milliseconds: 50));
    expect(left(tester, _second), 0);
    await tester.pumpAndSettle();
  });

  testWidgets('works as a page', (tester) async {
    await pumpPage(
      tester,
      Navigator(
        pages: const [
          CPage(child: SizedBox.expand(key: _first)),
          CPage(
            transition: CTransition.slide,
            child: SizedBox.expand(key: _second),
          ),
        ],
        onDidRemovePage: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    expect(left(tester, _second), 0);
    await tester.flingFrom(const Offset(5, 400), const Offset(120, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byKey(_second), findsNothing);
  });

  for (final (name, transition) in [
    ('fade', CTransition.fade),
    ('rise', CTransition.rise),
  ]) {
    testWidgets('a page below a $name stays in place', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await pumpPage(
        tester,
        Navigator(
          key: navigator,
          onGenerateRoute: (_) => CPageRoute<void>(
            transition: CTransition.slide,
            builder: (_) => const SizedBox.expand(key: _first),
          ),
        ),
      );
      navigator.currentState!
          .push(
            CPageRoute<void>(
              transition: transition,
              builder: (_) => const SizedBox.expand(key: _second),
            ),
          )
          .ignore();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(left(tester, _first), 0);
      await tester.pumpAndSettle();
    }, variant: ios);
  }
}
