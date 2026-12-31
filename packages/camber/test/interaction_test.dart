import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('touch outside text and OTP fields dismisses the keyboard', (
    tester,
  ) async {
    for (final otp in [false, true]) {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpPage(
        tester,
        Center(
          child: otp ? COtpField(focusNode: node) : CTextField(focusNode: node),
        ),
      );
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);
      await tester.pump();
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(node.hasFocus, isFalse);
    }
  });

  testWidgets('only valid submissions dismiss field focus', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    final form = CFormController();
    await pumpPage(
      tester,
      Center(
        child: CForm(
          controller: form,
          onSubmit: () {},
          child: CTextField(focusNode: node, validator: CValidators.required()),
        ),
      ),
    );
    await form.submit();
    await tester.pump();
    expect(node.hasFocus, isTrue);
    await tester.enterText(find.byType(EditableText), 'value');
    await tester.pump();
    await form.submit();
    await tester.pumpAndSettle();
    expect(node.hasFocus, isFalse);
  });

  testWidgets('modal routes borrow focus and return it on close', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpPage(tester, Center(child: CTextField(focusNode: node)));
    node.requestFocus();
    await tester.pump();
    for (final sheet in [false, true]) {
      expect(node.hasFocus, isTrue);
      final closed = sheet
          ? CSheet.show<void>(
              page,
              builder: (_) => const CSheet(child: Text('Modal')),
            )
          : CDialog.show<void>(
              page,
              builder: (_) => const Center(child: Text('Modal')),
            );
      await tester.pumpAndSettle();
      expect(node.hasFocus, isFalse);
      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      await closed;
    }
    expect(node.hasFocus, isTrue);
  });

  testWidgets('delayed entrance cancels cleanly and skips reduced motion', (
    tester,
  ) async {
    Widget show({required bool visible}) => Center(
      child: CReveal(
        visible: visible,
        animateOnMount: true,
        delay: const Duration(milliseconds: 100),
        child: const Text('Ready'),
      ),
    );
    await pumpPage(tester, show(visible: true));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Ready'), findsNothing);
    await pumpPage(tester, show(visible: false));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Ready'), findsNothing);
    await pumpPage(tester, show(visible: true));
    await tester.pump(const Duration(milliseconds: 110));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    await pumpPage(tester, const SizedBox());
    await pumpPage(tester, show(visible: true), still: true);
    expect(find.text('Ready'), findsOneWidget);
  });

  testWidgets(
    'one pulse per action, respecting overrides and disabled controls',
    (tester) async {
      final pulses = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            pulses.add(call.arguments);
          }
          return null;
        },
      );
      await pumpPage(
        tester,
        Column(
          children: [
            CPressable.child(onPressed: () {}, child: const Text('Custom')),
            CButton('Delete', color: .danger, onPressed: () {}),
            CButton('Silent', haptic: .none, onPressed: () {}),
            const CButton('Disabled', onPressed: null),
            CTheme(
              data: const CThemeData(haptics: .off),
              child: CButton('Muted', onPressed: () {}),
            ),
            CSwitch(value: false, onChanged: (_) {}),
          ],
        ),
        theme: const CThemeData(haptics: .on),
      );
      for (final name in ['Custom', 'Delete', 'Silent', 'Disabled', 'Muted']) {
        await tester.tap(find.text(name));
      }
      await tester.tap(find.byType(CSwitch));
      await tester.pumpAndSettle();
      expect(pulses, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.selectionClick',
      ]);
    },
  );

  testWidgets('a page without an app bar owns both system bars', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const CScaffold(
        style: .new(background: .new(0xFF101010)),
        children: [],
      ),
    );
    final style = tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        )
        .value;
    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
    expect(style.systemNavigationBarColor, const Color(0x00000000));
    expect(style.statusBarColor, const Color(0x00000000));
  });

  testWidgets('a field makes room for its error over several frames', (
    tester,
  ) async {
    Widget field(String? error) => Center(child: CTextField(error: error));
    double height() => tester.getSize(find.byType(CTextField)).height;
    await pumpPage(tester, field(null));
    final before = height();
    await pumpPage(tester, field('Required'));
    await tester.pump(const Duration(milliseconds: 40));
    final during = height();
    await tester.pumpAndSettle();
    expect(during, greaterThan(before));
    expect(during, lessThan(height()));
    await pumpPage(tester, field(null));
    await tester.pumpAndSettle();
    expect(height(), before);
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('loading fades the button label without resizing', (
    tester,
  ) async {
    Widget button({required bool loading}) => Center(
      child: CButton('Submit order', loading: loading, onPressed: () {}),
    );
    await pumpPage(tester, button(loading: false));
    final size = tester.getSize(find.byType(CButton));
    await pumpPage(tester, button(loading: true));
    await tester.pump(const Duration(milliseconds: 40));
    final label = find
        .ancestor(of: find.text('Submit order'), matching: find.byType(Opacity))
        .first;
    expect(tester.widget<Opacity>(label).opacity, inExclusiveRange(0, 1));
    expect(tester.getSize(find.byType(CButton)), size);
    await pumpPage(tester, button(loading: false));
    await tester.pumpAndSettle();
    expect(find.byType(CSpinner), findsNothing);
  });
}
