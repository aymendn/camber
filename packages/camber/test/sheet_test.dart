import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFE11D48);
const ValueKey<String> _content = ValueKey('content');

void main() {
  late BuildContext page;
  late CSheetController sheet;

  setUp(() => sheet = CSheetController());
  tearDown(() => sheet.dispose());

  Future<void> pumpApp(
    WidgetTester tester, {
    Widget? body,
    CThemeData? theme,
    bool still = false,
    TextDirection direction = TextDirection.ltr,
  }) async {
    // 772 is left for a sheet: 800 minus the gap at the top.
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: _red,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Directionality(
            textDirection: direction,
            child: CTheme(data: theme, mode: CThemeMode.light, child: child!),
          ),
        ),
        home: Builder(
          builder: (context) {
            page = context;
            return body ?? const SizedBox.expand();
          },
        ),
      ),
    );
  }

  Future<T?> open<T>({
    List<CDetent> detents = const [.fit],
    int initialDetent = 0,
    bool dismissible = true,
    bool draggable = true,
    CSheetVariant variant = CSheetVariant.attached,
    CSheetBarrier barrier = CSheetBarrier.dim,
    ValueChanged<int>? onDetentChanged,
    WidgetBuilder? builder,
  }) => CSheet.show<T>(
    page,
    controller: sheet,
    detents: detents,
    initialDetent: initialDetent,
    dismissible: dismissible,
    draggable: draggable,
    variant: variant,
    barrier: barrier,
    onDetentChanged: onDetentChanged,
    builder:
        builder ??
        (context) => const SizedBox(key: _content, height: 300, width: 100),
  );

  Widget list({int count = 50, ValueChanged<ScrollMetrics>? onScroll}) =>
      CSheet(
        title: 'List',
        actions: [CButton('Done', onPressed: () {})],
        childScrolls: true,
        child: ListView.builder(
          itemCount: count,
          itemExtent: 50,
          itemBuilder: (context, index) => Text('Item $index'),
        ),
      );

  double scrolled(WidgetTester tester) => tester
      .state<ScrollableState>(find.byType(Scrollable).last)
      .position
      .pixels;

  testWidgets('fits its content and returns a result', (tester) async {
    await pumpApp(tester);
    final result = open<int>();
    await tester.pumpAndSettle();
    expect(sheet.height, 300);
    expect(sheet.progress, 1);
    expect(tester.getRect(find.byKey(_content)).top, 500);
    expect(tester.getRect(find.byKey(_content)).width, 400);

    Navigator.pop(tester.element(find.byKey(_content)), 7);
    await tester.pumpAndSettle();
    expect(await result, 7);
    expect(find.byKey(_content), findsNothing);
    expect(sheet.isAttached, isFalse);
  });

  testWidgets('opens smoothly, without going too far', (tester) async {
    await pumpApp(tester);
    unawaited(open<void>());
    await tester.pump();
    final heights = <double>[];
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      heights.add(sheet.height);
    }
    expect(heights.first, lessThan(60));
    expect(heights, orderedEquals([...heights]..sort()));
    expect(heights.last, 300);
  });

  testWidgets('closes when tapping outside, going back or pressing escape', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final close in <Future<void> Function()>[
      () => tester.tapAt(const Offset(200, 100)),
      () => tester.binding.handlePopRoute(),
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    ]) {
      unawaited(open<void>());
      await tester.pumpAndSettle();
      expect(find.byKey(_content), findsOneWidget);
      await close();
      await tester.pumpAndSettle();
      expect(find.byKey(_content), findsNothing);
    }
  });

  testWidgets('closes with a drag past the middle or a small flick', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(open<void>());
    await tester.pumpAndSettle();

    // Let go early: it comes back.
    await tester.timedDrag(
      find.byKey(_content),
      const Offset(0, 80),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(sheet.height, 300);

    await tester.fling(find.byKey(_content), const Offset(0, 60), 900);
    await tester.pumpAndSettle();
    expect(find.byKey(_content), findsNothing);

    unawaited(open<void>());
    await tester.pumpAndSettle();
    await tester.timedDrag(
      find.byKey(_content),
      const Offset(0, 250),
      const Duration(seconds: 2),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_content), findsNothing);
  });

  testWidgets('follows the finger, and resists past its limits', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(open<void>());
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(const Offset(200, 700));
    await finger.moveBy(const Offset(0, 30));
    await finger.moveBy(const Offset(0, 50));
    final start = sheet.height;
    await finger.moveBy(const Offset(0, 50));
    expect(sheet.height, start - 50);
    await finger.moveBy(const Offset(0, -250));
    expect(sheet.height, inExclusiveRange(300, 340));
    await finger.up();
    await tester.pumpAndSettle();
    expect(sheet.height, 300);
  });

  testWidgets('stays open if it is not dismissible', (tester) async {
    await pumpApp(tester);
    unawaited(open<void>(dismissible: false));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    await tester.fling(find.byKey(_content), const Offset(0, 200), 3000);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(sheet.height, 300);

    Navigator.pop(tester.element(find.byKey(_content)));
    await tester.pumpAndSettle();
    expect(find.byKey(_content), findsNothing);
  });

  testWidgets('a PopScope inside can keep it open', (tester) async {
    await pumpApp(tester);
    var asked = 0;
    unawaited(
      open<void>(
        builder: (context) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (_, _) => asked++,
          child: const SizedBox(key: _content, height: 300),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(find.byKey(_content), const Offset(0, 100), 1500);
    await tester.pumpAndSettle();
    expect(asked, 1);
    expect(sheet.height, 300);
  });

  testWidgets('moves between detents by drag, flick, handle and controller', (
    tester,
  ) async {
    await pumpApp(tester);
    final seen = <int>[];
    unawaited(
      open<void>(
        detents: const [.height(200), .fraction(.5), .fraction(1)],
        initialDetent: 1,
        onDetentChanged: seen.add,
      ),
    );
    await tester.pumpAndSettle();
    expect(sheet.height, 386);
    expect(sheet.position, 1);

    await tester.fling(find.byKey(_content), const Offset(0, -60), 800);
    await tester.pumpAndSettle();
    expect(sheet.height, 772);
    expect(sheet.detent, 2);

    sheet.animateTo(0);
    await tester.pumpAndSettle();
    expect(sheet.height, 200);

    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel('Resize'));
    await tester.pumpAndSettle();
    expect(sheet.height, 386);
    expect(seen, [2, 0, 1]);
    handle.dispose();
  });

  testWidgets('one drag grows the sheet, then scrolls the list, and back', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(
      open<void>(
        detents: const [.fraction(.5), .fraction(1)],
        builder: (context) => list(),
      ),
    );
    await tester.pumpAndSettle();
    // The actions are visible at every detent.
    expect(tester.getRect(find.text('Done')).bottom, lessThan(800));

    final finger = await tester.startGesture(const Offset(200, 600));
    await finger.moveBy(const Offset(0, -30));
    await finger.moveBy(const Offset(0, -200));
    await tester.pump();
    expect(sheet.height, inExclusiveRange(386, 772));
    expect(scrolled(tester), 0);

    await finger.moveBy(const Offset(0, -300));
    await tester.pump();
    expect(sheet.height, 772);
    final offset = scrolled(tester);
    expect(offset, greaterThan(50));

    await finger.moveBy(Offset(0, offset + 100));
    await tester.pump();
    expect(scrolled(tester), 0);
    expect(sheet.height, closeTo(672, 1));

    await finger.up();
    await tester.pumpAndSettle();
    expect(sheet.height, 772);
    expect(tester.getRect(find.text('Done')).bottom, lessThan(800));
  });

  testWidgets('flicking a list down closes the sheet only from its top', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(
      open<void>(detents: const [.fraction(1)], builder: (context) => list()),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(scrolled(tester), greaterThan(300));
    await tester.fling(find.byType(ListView), const Offset(0, 100), 1000);
    await tester.pumpAndSettle();
    expect(sheet.height, 772);

    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    if (sheet.isAttached) {
      await tester.fling(find.byType(ListView), const Offset(0, 100), 1500);
      await tester.pumpAndSettle();
    }
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('a mouse wheel scrolls the list and leaves the sheet alone', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(
      open<void>(
        detents: const [.fraction(.5), .fraction(1)],
        builder: (context) => list(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(200, 600),
        scrollDelta: Offset(0, 120),
      ),
    );
    await tester.pumpAndSettle();
    expect(scrolled(tester), 120);
    expect(sheet.height, 386);
  });

  testWidgets('peeks with its header and actions only', (tester) async {
    await pumpApp(tester);
    unawaited(
      open<void>(
        detents: const [.peek, .fit],
        builder: (context) => CSheet(
          title: 'Trip',
          actions: [CButton('Go', onPressed: () {})],
          child: const SizedBox(key: _content, height: 200),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final peek = sheet.height;
    expect(tester.getRect(find.text('Go')).bottom, lessThan(800));
    sheet.animateTo(1);
    await tester.pumpAndSettle();
    expect(sheet.height, peek + 200);
  });

  testWidgets('pages resize immediately and keep actions at the bottom', (
    tester,
  ) async {
    await pumpApp(tester);
    final step = ValueNotifier(0);
    addTearDown(step.dispose);
    unawaited(
      open<void>(
        builder: (_) => ValueListenableBuilder(
          valueListenable: step,
          builder: (_, value, _) => CSheet.pages(
            step: value,
            pages: const [
              CSheet(
                title: 'Details',
                actions: [SizedBox(height: 64), Text('Next')],
                child: SizedBox(height: 240),
              ),
              CSheet(actions: [Text('Done')]),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tall = sheet.height;
    final bottom = tester.getBottomLeft(find.text('Next')).dy;
    for (final page in [1, 0]) {
      final before = sheet.height;
      step.value = page;
      await tester.pump();
      await tester.pump();
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(sheet.height, page == 1 ? lessThan(before) : greaterThan(before));
      final action = find.text(page == 1 ? 'Done' : 'Next');
      expect(tester.getBottomLeft(action).dy, closeTo(bottom, .1));
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(action).dy, closeTo(bottom, .1));
    }
    expect(sheet.height, closeTo(tall, .1));
  });

  testWidgets('springs to a new height when its content changes', (
    tester,
  ) async {
    await pumpApp(tester);
    final height = ValueNotifier<double>(200);
    addTearDown(height.dispose);
    unawaited(
      open<void>(
        builder: (context) => ValueListenableBuilder(
          valueListenable: height,
          builder: (context, value, _) => SizedBox(height: value),
        ),
      ),
    );
    await tester.pumpAndSettle();
    height.value = 400;
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(sheet.height, inExclusiveRange(200, 400));
    await tester.pumpAndSettle();
    expect(sheet.height, 400);
    height.value = 100;
    await tester.pumpAndSettle();
    expect(sheet.height, 100);
  });

  testWidgets('stays right above the keyboard, on every frame', (tester) async {
    await pumpApp(tester);
    unawaited(
      open<void>(
        builder: (context) => CSheet(
          title: 'Email',
          actions: [CButton('Send', onPressed: () {})],
          child: const CTextField(placeholder: 'name@example.com'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double gap() =>
        800 -
        tester.view.viewInsets.bottom -
        tester.getRect(find.byType(CButton)).bottom;
    final before = gap();
    for (final keyboard in [40.0, 170.0, 300.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pump();
      expect(gap(), closeTo(before, .01));
    }
  });

  testWidgets('a tall sheet shrinks to make room for the keyboard', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(
      open<void>(detents: const [.fraction(1)], builder: (context) => list()),
    );
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(sheet.height, 472);
    expect(tester.getRect(find.byType(CSheet)).top, 28);
    expect(tester.getRect(find.text('Done')).bottom, lessThan(500));

    // A landscape phone, where the keyboard leaves almost nothing.
    tester.view
      ..physicalSize = const Size(800, 360)
      ..viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('stacked sheets push back, and close one by one or together', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(open<void>());
    await tester.pumpAndSettle();
    final top = tester.getRect(find.byKey(_content)).top;

    const second = ValueKey('second');
    void openSecond() => unawaited(
      CSheet.show<void>(
        tester.element(find.byKey(_content)),
        builder: (context) => const SizedBox(key: second, height: 300),
      ),
    );
    openSecond();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_content)).top, closeTo(top - 10, .1));
    expect(tester.getRect(find.byKey(_content)).width, closeTo(376, .1));

    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(find.byKey(second), findsNothing);
    expect(tester.getRect(find.byKey(_content)).top, top);

    openSecond();
    await tester.pumpAndSettle();
    Navigator.popUntil(
      tester.element(find.byKey(second)),
      (route) => route is! CSheetRoute,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_content), findsNothing);
  });

  testWidgets('without a barrier, the page behind stays usable', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => taps++,
      ),
    );
    unawaited(open<void>(barrier: CSheetBarrier.none));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(sheet.isAttached, isTrue);
    await tester.tapAt(const Offset(200, 700));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('floating sheets keep their margin', (tester) async {
    await pumpApp(tester);
    unawaited(open<void>(variant: CSheetVariant.floating));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(_content)),
      const Rect.fromLTRB(12, 488, 388, 788),
    );
  });

  testWidgets('follows the scoped theme it was opened from', (tester) async {
    late StateSetter update;
    var radius = 4.0;
    late BuildContext scoped;
    await pumpApp(
      tester,
      body: StatefulBuilder(
        builder: (context, setState) {
          update = setState;
          return CTheme(
            data: CThemeData(
              accent: const .from(_red),
              styles: [CSheetStyle(panel: .new(radius: .all(radius)))],
            ),
            child: Builder(
              builder: (context) {
                scoped = context;
                return const SizedBox();
              },
            ),
          );
        },
      ),
    );
    unawaited(
      CSheet.show<void>(
        scoped,
        builder: (context) => ColoredBox(
          key: _content,
          color: CTheme.of(context).colors.accent,
          child: const SizedBox(height: 100),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<ColoredBox>(find.byKey(_content)).color, _red);
    double corner() => tester
        .widget<ClipRSuperellipse>(find.byType(ClipRSuperellipse))
        .borderRadius
        .resolve(TextDirection.ltr)
        .topLeft
        .x;
    expect(corner(), 4);
    update(() => radius = 40);
    await tester.pumpAndSettle();
    expect(corner(), 40);
  });

  testWidgets('fades in place with reduced motion', (tester) async {
    await pumpApp(tester, still: true);
    unawaited(open<void>());
    await tester.pump();
    await tester.pump();
    expect(tester.getRect(find.byKey(_content)).top, 500);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 100));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 5));
    expect(tester.getRect(find.byKey(_content)).top, 500);
    await tester.pumpAndSettle();
    expect(find.byKey(_content), findsNothing);
  });

  testWidgets('can be reopened while it is still closing', (tester) async {
    await pumpApp(tester);
    unawaited(open<void>());
    await tester.pumpAndSettle();
    Navigator.pop(tester.element(find.byKey(_content)));
    await tester.pump(const Duration(milliseconds: 60));
    unawaited(open<void>());
    await tester.pumpAndSettle();
    expect(find.byKey(_content), findsOneWidget);
    expect(sheet.height, 300);
  });

  testWidgets('can be closed before it was ever shown', (tester) async {
    await pumpApp(tester);
    unawaited(open<void>());
    Navigator.pop(page);
    await tester.pumpAndSettle();
    expect(find.byKey(_content), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CSheet has a labelled close button and heading', (tester) async {
    await pumpApp(tester);
    final handle = tester.ensureSemantics();
    unawaited(
      open<void>(
        builder: (context) => const CSheet(
          title: 'Title',
          description: 'Description',
          closeButton: true,
          centered: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Title')),
      isSemantics(label: 'Title', isHeader: true, namesRoute: true),
    );
    expect(tester.getCenter(find.text('Title')).dx, 200);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
    handle.dispose();
  });
}
