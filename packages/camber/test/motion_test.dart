import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

Widget _flip(BuildContext context, Animation<double> animation, Widget child) =>
    RotationTransition(
      key: const ValueKey('flip'),
      turns: animation,
      child: child,
    );

CThemeData _theme(CMotion motion) => CThemeData(motion: motion);

/// The value of a spring [ms] after it started to move from 0 to 1.
Future<double> _after(
  WidgetTester tester,
  int ms, {
  CMotion motion = CMotion.standard,
  CSpring spring = CSpring.press,
  bool still = false,
}) async {
  var value = 0.0;
  Widget build(double target) => CSpringBuilder(
    target: target,
    spring: spring,
    builder: (_, v, _) {
      value = v;
      return const SizedBox();
    },
  );
  await tester.pumpWidget(const SizedBox());
  await pumpPage(tester, build(0), theme: _theme(motion), still: still);
  await pumpPage(tester, build(1), theme: _theme(motion), still: still);
  await tester.pump();
  await tester.pump(Duration(milliseconds: ms));
  final result = value;
  await tester.pumpAndSettle();
  return result;
}

void main() {
  test('motion is const and compares by value', () {
    const a = CMotion(pop: .new(ms: 600, bounce: .4), page: .fade, speed: 2);
    expect(
      a,
      const CMotion(pop: .new(ms: 600, bounce: .4), page: .fade, speed: 2),
    );
    expect(a, isNot(CMotion.standard));
    expect(CSpring.pop.resolve(a), const CSpring(ms: 300, bounce: .4));
    expect(const CSpring(ms: 80).resolve(a), const CSpring(ms: 80));
  });

  testWidgets('the theme sets how fast and how springy things are', (
    tester,
  ) async {
    final normal = await _after(tester, 80);
    final fast = await _after(tester, 80, motion: const CMotion(speed: 3));
    final slow = await _after(tester, 80, motion: const CMotion(speed: .3));
    expect(fast, greaterThan(normal));
    expect(slow, lessThan(normal));
    expect(
      await _after(tester, 150, spring: const CSpring(bounce: .5)),
      greaterThan(1),
    );
    expect(
      await _after(tester, 50, spring: const .curve(Curves.linear, ms: 100)),
      moreOrLessEquals(.5, epsilon: .01),
    );
  });

  testWidgets('no motion and reduced motion jump', (tester) async {
    expect(await _after(tester, 0, motion: CMotion.none), 1);
    expect(
      await _after(tester, 0, still: true, spring: const CSpring(ms: 900)),
      1,
    );
  });

  testWidgets('a dialog arrives the way the theme or the call says', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const SizedBox(),
      theme: _theme(
        const CMotion(
          dialog: .new(scale: .2, spring: .new(ms: 300, bounce: .5)),
        ),
      ),
    );
    unawaited(
      CDialog.show<void>(page, builder: (_) => const CDialog(title: 'Hi')),
    );
    await tester.pump();
    var largest = 0.0;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final scale = tester
          .widget<ScaleTransition>(find.byType(ScaleTransition).last)
          .scale
          .value;
      if (scale > largest) largest = scale;
    }
    expect(largest, greaterThan(1.02));
    Navigator.pop(page);
    await tester.pumpAndSettle();
    expect(find.text('Hi'), findsNothing);

    unawaited(
      CDialog.show<void>(
        page,
        transition: const .custom(_flip),
        builder: (_) => const CDialog(title: 'Hi'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('flip')), findsOneWidget);
  });

  testWidgets('one setting changes every page and every menu', (tester) async {
    await pumpPage(
      tester,
      Center(
        child: CPopover(
          content: (_) => const Text('panel'),
          builder: (_, popover) => CButton('open', onPressed: popover.open),
        ),
      ),
      theme: _theme(const CMotion(page: .custom(_flip), menu: .custom(_flip))),
    );
    await tester.pumpAndSettle();
    final flips = find.byKey(const ValueKey('flip'));
    final before = flips.evaluate().length;
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('panel'), findsOneWidget);
    expect(flips.evaluate().length, before + 1);
  });

  testWidgets('CReveal makes room, and is really gone when hidden', (
    tester,
  ) async {
    Widget build({required bool visible}) => Column(
      children: [
        CReveal(
          visible: visible,
          transition: const .new(opacity: 0, scale: .8, turns: .1, blur: 8),
          child: const SizedBox(height: 100, child: Text('child')),
        ),
        const Text('after'),
      ],
    );
    await pumpPage(tester, build(visible: true));
    expect(tester.getTopLeft(find.text('after')).dy, 100);
    await pumpPage(tester, build(visible: false));
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getTopLeft(find.text('after')).dy, inExclusiveRange(0, 100));
    await tester.pumpAndSettle();
    expect(find.text('child'), findsNothing);
    expect(tester.getTopLeft(find.text('after')).dy, 0);
  });

  testWidgets('CReveal clips during collapse and unclips when settled', (
    tester,
  ) async {
    Widget build({required bool visible}) => Column(
      children: [
        CReveal(
          visible: visible,
          transition: CTransition.reveal,
          child: const SizedBox(height: 80, child: Text('banner')),
        ),
        const Text('below'),
      ],
    );
    await pumpPage(tester, build(visible: true));
    final box = tester.renderObject(find.byType(CReveal));
    expect(box.describeApproximatePaintClip(box), isNull);

    await pumpPage(tester, build(visible: false));
    await tester.pump(const Duration(milliseconds: 60));
    final midHeight = tester.getTopLeft(find.text('below')).dy;
    expect(midHeight, inExclusiveRange(0, 80));
    // Clip is active while the room is smaller than the child so it never
    // paints over the sibling below.
    final room = tester
        .renderObjectList(
          find.descendant(
            of: find.byType(CReveal),
            matching: find.byWidgetPredicate(
              (widget) => widget.runtimeType.toString() == '_Room',
            ),
          ),
        )
        .single;
    final clip = room.describeApproximatePaintClip(room);
    expect(clip, isNotNull);
    expect(clip!.bottom, lessThanOrEqualTo(midHeight + .01));

    await pumpPage(tester, build(visible: true));
    await tester.pumpAndSettle();
    expect(room.describeApproximatePaintClip(room), isNull);
    expect(tester.getTopLeft(find.text('below')).dy, 80);
  });

  testWidgets('CReveal exits crisply without bouncing back on lively motion', (
    tester,
  ) async {
    Widget build({required bool visible}) => Column(
      children: [
        CReveal(
          visible: visible,
          transition: const CTransition(
            opacity: 0,
            scale: .9,
            alignment: Alignment.topCenter,
            spring: CSpring.pop,
          ),
          child: const SizedBox(height: 100, child: Text('bouncy')),
        ),
        const Text('after'),
      ],
    );
    await pumpPage(tester, build(visible: true), theme: _theme(CMotion.lively));
    expect(
      tester.widget<ScaleTransition>(find.byType(ScaleTransition)).alignment,
      Alignment.topCenter,
    );

    await pumpPage(
      tester,
      build(visible: false),
      theme: _theme(CMotion.lively),
    );
    var previousY = 100.0;
    var previousOpacity = 1.0;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final y = tester.getTopLeft(find.text('after')).dy;
      expect(y, lessThanOrEqualTo(previousY + .01));
      previousY = y;
      final fade = find.descendant(
        of: find.byType(CReveal),
        matching: find.byType(FadeTransition),
      );
      if (fade.evaluate().isNotEmpty) {
        final opacity = tester.widget<FadeTransition>(fade).opacity.value;
        expect(opacity, lessThanOrEqualTo(previousOpacity + .01));
        previousOpacity = opacity;
      }
    }
    await tester.pumpAndSettle();
    expect(find.text('bouncy'), findsNothing);
    expect(tester.getTopLeft(find.text('after')).dy, 0);
  });

  testWidgets('CReveal supports custom exit and horizontal axis', (
    tester,
  ) async {
    Widget build({required bool visible}) => Row(
      children: [
        CReveal(
          visible: visible,
          axis: Axis.horizontal,
          transition: const CTransition(opacity: 0, scale: .9),
          exit: const CTransition.custom(_flip),
          child: const SizedBox(width: 120, height: 40, child: Text('chip')),
        ),
        const Text('next'),
      ],
    );
    await pumpPage(tester, build(visible: true));
    expect(tester.getTopLeft(find.text('next')).dx, 120);
    expect(find.byKey(const ValueKey('flip')), findsNothing);

    await pumpPage(tester, build(visible: false));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const ValueKey('flip')), findsOneWidget);
    expect(tester.getTopLeft(find.text('next')).dx, inExclusiveRange(0, 120));

    await tester.pumpAndSettle();
    expect(find.text('chip'), findsNothing);
    expect(tester.getTopLeft(find.text('next')).dx, 0);
  });

  testWidgets('a dialog moves like the theme around its button', (
    tester,
  ) async {
    late BuildContext inner;
    await pumpPage(
      tester,
      CTheme(
        data: const CThemeData(motion: CMotion.none),
        child: Builder(
          builder: (context) {
            inner = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    CDialog.show<void>(
      inner,
      transition: CTransition.zoom,
      builder: (_) => const CDialog(title: 'Hi'),
    ).ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    final route = ModalRoute.of(tester.element(find.text('Hi')))!;
    expect(route.animation!.value, 1);
  });

  testWidgets('CMotion.none stops everything that loops', (tester) async {
    await pumpPage(
      tester,
      theme: const CThemeData(motion: CMotion.none),
      Column(
        children: [
          for (final variant in CSpinnerVariant.values)
            CSpinner(variant: variant),
          const CProgress(value: null),
          const CProgress.circle(value: null),
          for (final effect in CSkeletonEffect.values)
            CSkeleton(height: 10, style: CSkeletonStyle(effect: effect)),
        ],
      ),
    );
    await tester.pumpAndSettle();
  });
}
