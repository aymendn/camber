import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _page(Widget child, {bool still = false, CMotion? motion, Key? key}) =>
    CApp(
      key: key,
      theme: motion == null ? null : CThemeData(motion: motion),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Center(child: SizedBox(width: 180, child: child)),
        ),
      ),
    );

Finder _icon(CToolStatus status) => find.byKey(ValueKey(status));

/// The smallest opacity around what [finder] finds.
double _opacity(WidgetTester tester, Finder finder) => tester
    .widgetList(
      find.ancestor(
        of: finder,
        matching: find.byWidgetPredicate(
          (widget) => widget is FadeTransition || widget is Opacity,
        ),
      ),
    )
    .map(
      (widget) => widget is Opacity
          ? widget.opacity
          : (widget as FadeTransition).opacity.value,
    )
    .fold(1, math.min);

void main() {
  testWidgets('tool retains expanded details as the app updates status', (
    tester,
  ) async {
    Widget tool(CToolStatus status) => _page(
      CToolCall(
        'Search documents',
        status: status,
        child: CButton('Details', onPressed: () {}),
      ),
    );
    await tester.pumpWidget(tool(.running));
    expect(
      tester.getSemantics(find.textContaining('Running')),
      isSemantics(
        label: 'Search documents\nRunning',
        isLiveRegion: true,
        isButton: true,
        hasTapAction: true,
        isExpanded: false,
      ),
    );
    expect(find.byType(CSpinner), findsOneWidget);
    expect(find.text('Details').hitTestable(), findsNothing);
    await tester.tap(find.textContaining('Running'));
    await tester.pumpWidget(tool(.failed));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.textContaining('Failed')),
      isSemantics(
        label: 'Search documents\nFailed',
        isLiveRegion: true,
        hasTapAction: true,
        isExpanded: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Details')),
      isSemantics(label: 'Details', isLiveRegion: false, hasTapAction: true),
    );
    expect(find.text('Details').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reasoning toggles summary accessibility', (tester) async {
    await tester.pumpWidget(
      _page(const CReasoning(child: Text('Compared options'))),
    );
    expect(find.semantics.byLabel('Compared options'), findsNothing);
    await tester.tap(find.text('Reasoning'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Compared options'), findsOne);
    await tester.tap(find.text('Reasoning'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Compared options'), findsNothing);
  });

  testWidgets('closing details can no longer be tapped', (tester) async {
    var taps = 0;
    Widget page({required bool open}) => _page(
      CToolCall(
        'Search',
        status: .completed,
        open: open,
        child: CButton('Details', onPressed: () => taps++),
      ),
    );
    await tester.pumpWidget(page(open: true));
    await tester.pumpWidget(page(open: false));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Details'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(taps, 0);
  });

  testWidgets('a new status is announced from the start', (tester) async {
    Widget page(CToolStatus status) =>
        _page(CToolCall('Search', status: status, child: const Text('Result')));
    await tester.pumpWidget(page(.running));
    await tester.pumpWidget(page(.completed));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester.getSemantics(find.text('Search')),
      isSemantics(label: 'Search\nCompleted', isLiveRegion: true),
    );
  });

  testWidgets('a bouncing spring takes the buttons away once', (tester) async {
    Widget page(CApprovalDecision? value) => _page(
      motion: .lively,
      CApproval('Share?', value: value, onChanged: (_) {}),
    );
    await tester.pumpWidget(page(null));
    await tester.pumpWidget(page(.approved));
    var mounted = true;
    var changes = 0;
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final now = find.byType(CButton).evaluate().isNotEmpty;
      if (now != mounted) changes++;
      mounted = now;
    }
    expect(mounted, isFalse);
    expect(changes, 1);
  });

  testWidgets('the app can open and close details', (tester) async {
    final asked = <bool>[];
    Widget all({required bool open}) => _page(
      Column(
        mainAxisSize: .min,
        children: [
          CToolCall(
            'Search',
            status: .completed,
            open: open,
            onChanged: asked.add,
            child: const Text('Result'),
          ),
          CReasoning(
            open: open,
            onChanged: asked.add,
            child: const Text('Summary'),
          ),
          CSources(
            open: open,
            onChanged: asked.add,
            children: const [CCitation('Report')],
          ),
        ],
      ),
    );
    await tester.pumpWidget(all(open: false));
    for (final header in ['Search', 'Reasoning', 'Sources (1)']) {
      await tester.tap(find.text(header));
      await tester.pumpAndSettle();
    }
    expect(asked, [true, true, true]);
    for (final text in ['Result', 'Summary', 'Report']) {
      expect(find.text(text).hitTestable(), findsNothing);
    }
    await tester.pumpWidget(all(open: true));
    await tester.pumpAndSettle();
    for (final text in ['Result', 'Summary', 'Report']) {
      expect(find.text(text).hitTestable(), findsOneWidget);
    }
  });

  testWidgets('approval reports decisions and waits for app confirmation', (
    tester,
  ) async {
    final decisions = <CApprovalDecision>[];
    Widget request({CApprovalDecision? value, bool enabled = true}) => _page(
      CApproval(
        'Share this document?',
        description: 'Visible to everyone',
        onChanged: enabled ? decisions.add : null,
        value: value,
      ),
    );
    await tester.pumpWidget(request());
    await tester.tap(find.text('Deny'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(decisions, [CApprovalDecision.denied, CApprovalDecision.approved]);
    await tester.pumpWidget(request(enabled: false));
    await tester.tap(find.text('Approve'));
    expect(decisions, hasLength(2));
    await tester.pumpWidget(request(value: .approved));
    for (final button in tester.widgetList<CButton>(find.byType(CButton))) {
      expect(button.onPressed, isNull, reason: 'leaves as it was');
    }
    expect(find.byType(CButton).hitTestable(), findsNothing);
    expect(find.semantics.byLabel('Approve'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(CButton), findsNothing);
    expect(
      tester.getSemantics(find.text('Approved')),
      isSemantics(label: 'Approved', isLiveRegion: true),
    );
    expect(
      tester.getSemantics(find.text('Share this document?')),
      isSemantics(isLiveRegion: false),
    );
    await tester.pumpWidget(request(value: .denied));
    expect(
      tester.getSemantics(find.text('Denied')),
      isSemantics(label: 'Denied', isLiveRegion: true),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tool status morphs only when it changes', (tester) async {
    Widget tool(CToolStatus status, {String label = 'Status'}) => _page(
      CToolCall(
        'Search',
        status: status,
        statusLabel: label,
        child: const Text('Details'),
      ),
    );
    await tester.pumpWidget(tool(.pending));
    expect(tester.hasRunningAnimations, isFalse);
    expect(_opacity(tester, _icon(.pending)), 1);

    await tester.pumpWidget(tool(.pending, label: 'Other'));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacity(tester, _icon(.pending)), 1);

    await tester.pumpWidget(tool(.completed));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_icon(.pending), findsOneWidget);
    expect(_opacity(tester, _icon(.completed)), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(_icon(.pending), findsNothing);
    expect(_opacity(tester, _icon(.completed)), 1);
  });

  testWidgets('a decision replaces the buttons and is only sent once', (
    tester,
  ) async {
    final decisions = <CApprovalDecision>[];
    Widget request([CApprovalDecision? value]) =>
        _page(CApproval('Share?', onChanged: decisions.add, value: value));
    double height() => tester.getSize(find.byType(CApproval)).height;
    await tester.pumpWidget(request());
    expect(tester.hasRunningAnimations, isFalse);
    final before = height();

    // Still held down when the decision arrives.
    final approve = tester.getCenter(find.text('Approve'));
    final press = await tester.startGesture(approve);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(request(.denied));
    await tester.pump(const Duration(milliseconds: 60));
    await press.up();
    await tester.tapAt(approve);
    await tester.pump(const Duration(milliseconds: 60));
    expect(decisions, isEmpty);
    expect(find.text('Approve'), findsOneWidget);
    expect(find.semantics.byLabel('Approve'), findsNothing);
    expect(_opacity(tester, find.text('Denied')), inExclusiveRange(0, 1));
    final between = height();
    await tester.pumpAndSettle();
    expect(find.byType(CButton), findsNothing);
    expect(between, inExclusiveRange(height(), before));

    await tester.pumpWidget(request());
    await tester.pumpAndSettle();
    expect(find.text('Denied'), findsNothing);
    expect(height(), before);
    await tester.tap(find.text('Approve'));
    expect(decisions, [CApprovalDecision.approved]);
    await tester.pumpAndSettle();
  });

  testWidgets('the keyboard continues after the approval', (tester) async {
    for (final saves in [true, false]) {
      final request = ValueNotifier<(CApprovalDecision?, bool)>((null, true));
      addTearDown(request.dispose);
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        _page(
          key: ValueKey(saves),
          ValueListenableBuilder(
            valueListenable: request,
            builder: (context, state, _) => Column(
              children: [
                CButton('Before', onPressed: () {}),
                CApproval(
                  'Share?',
                  value: state.$1,
                  onChanged: !state.$2
                      ? null
                      : (value) => request.value = saves
                            ? (null, false)
                            : (value, true),
                ),
                CButton('After', focusNode: next, onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      request.value = (.approved, true);
      await tester.pumpAndSettle();
      expect(find.text('Approved'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(next.hasPrimaryFocus, isTrue);
    }
  });

  for (final (name, still, motion) in [
    ('reduced motion', true, null),
    ('a theme without motion', false, CMotion.none),
  ]) {
    testWidgets('$name changes the status and decision at once', (
      tester,
    ) async {
      Widget page(CToolStatus status, CApprovalDecision? value) => _page(
        still: still,
        motion: motion,
        Column(
          children: [
            CToolCall('Search', status: status, child: const Text('Details')),
            CApproval('Share?', onChanged: (_) {}, value: value),
          ],
        ),
      );
      await tester.pumpWidget(page(.pending, null));
      await tester.pumpWidget(page(.failed, .approved));
      await tester.pump();
      expect(_icon(.pending), findsNothing);
      expect(_opacity(tester, _icon(.failed)), 1);
      expect(find.byType(CButton), findsNothing);
      expect(_opacity(tester, find.text('Approved')), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }
}
