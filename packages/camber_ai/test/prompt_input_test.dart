import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const desktop = TargetPlatformVariant({TargetPlatform.macOS});
  const phone = TargetPlatformVariant({TargetPlatform.iOS});

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 400,
  }) async {
    await tester.pumpWidget(
      CApp(
        home: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
    // Not pumpAndSettle, because a spinner never settles.
    await tester.pump(const Duration(seconds: 1));
  }

  final field = find.byType(EditableText);
  Finder send() => find.bySemanticsLabel('Send message');
  Finder stop() => find.bySemanticsLabel('Stop response');

  Future<void> shiftEnter(WidgetTester tester, LogicalKeyboardKey held) async {
    await tester.sendKeyDownEvent(held);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(held);
  }

  testWidgets('sends trimmed text, clears it and keeps the focus', (
    tester,
  ) async {
    final sent = <String>[];
    await show(tester, CPromptInput(onSubmitted: sent.add));
    await tester.tap(send());
    expect(sent, isEmpty);

    await tester.enterText(field, '  Hello \n');
    await tester.pump();
    await tester.tap(send());
    await tester.pumpAndSettle();
    expect(sent, ['Hello']);
    final editable = tester.widget<EditableText>(field);
    expect(editable.controller.text, isEmpty);
    expect(editable.focusNode.hasFocus, isTrue);
  });

  testWidgets('Enter sends, Shift+Enter does not', (tester) async {
    final sent = <String>[];
    await show(tester, CPromptInput(onSubmitted: sent.add));
    await tester.enterText(field, 'Hi');
    await shiftEnter(tester, LogicalKeyboardKey.shiftLeft);
    expect(sent, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, ['Hi']);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, ['Hi'], reason: 'There is no text anymore.');
  }, variant: desktop);

  testWidgets('Enter leaves composing text to the input method', (
    tester,
  ) async {
    final sent = <String>[];
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await show(
      tester,
      CPromptInput(controller: controller, onSubmitted: sent.add),
    );
    await tester.showKeyboard(field);
    controller.value = const TextEditingValue(
      text: 'にほん',
      selection: TextSelection.collapsed(offset: 3),
      composing: TextRange(start: 0, end: 3),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, isEmpty);
    controller.clearComposing();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, ['にほん']);
  }, variant: desktop);

  testWidgets('on a phone only Ctrl+Enter sends', (tester) async {
    final sent = <String>[];
    await show(tester, CPromptInput(onSubmitted: sent.add));
    await tester.enterText(field, 'Hi');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, isEmpty);
    await shiftEnter(tester, LogicalKeyboardKey.controlLeft);
    expect(sent, ['Hi']);
  }, variant: phone);

  testWidgets('a single line newline never sends a draft', (tester) async {
    final sent = <String>[];
    await show(tester, CPromptInput(maxLines: 1, onSubmitted: sent.add));
    await tester.enterText(field, 'Still writing');
    await tester.testTextInput.receiveAction(TextInputAction.newline);
    await tester.pump();
    expect(sent, isEmpty);
    expect(find.text('Still writing'), findsOneWidget);
  }, variant: phone);

  testWidgets('the send key of a phone sends and keeps the keyboard', (
    tester,
  ) async {
    final sent = <String>[];
    await show(
      tester,
      CPromptInput(submitOnEnter: true, onSubmitted: sent.add),
    );
    await tester.enterText(field, 'Hi');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(sent, ['Hi']);
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
  }, variant: phone);

  testWidgets('a reply can be stopped, and a draft written but not sent', (
    tester,
  ) async {
    final sent = <String>[];
    var stops = 0;
    for (final status in [CPromptStatus.submitted, CPromptStatus.streaming]) {
      stops = 0;
      await show(
        tester,
        CPromptInput(
          status: status,
          onSubmitted: sent.add,
          onStop: () => stops++,
        ),
      );
      expect(send(), findsNothing);
      await tester.tap(stop());
      await tester.enterText(field, 'Next');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(stops, 2);
      expect(sent, isEmpty);
      expect(find.text('Next'), findsOneWidget);
    }
  }, variant: desktop);

  testWidgets('without onStop the send button shows that it is busy', (
    tester,
  ) async {
    await show(tester, CPromptInput(status: .submitted, onSubmitted: (_) {}));
    expect(find.byType(CSpinner), findsOneWidget);
    expect(stop(), findsNothing);
  });

  testWidgets('focus moves from the stop button to the text at the end', (
    tester,
  ) async {
    var stops = 0;
    Widget input(CPromptStatus status) => CPromptInput(
      status: status,
      onSubmitted: (_) {},
      onStop: () => stops++,
    );
    await show(tester, input(.streaming));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isFalse);
    expect(FocusManager.instance.primaryFocus!.debugLabel, 'Send');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(stops, 1);
    await show(tester, input(.ready));
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
  }, variant: desktop);

  testWidgets('an error is shown, and the prompt can be sent again', (
    tester,
  ) async {
    final sent = <String>[];
    final controller = TextEditingController(text: 'Again');
    addTearDown(controller.dispose);
    await show(
      tester,
      CPromptInput(
        status: .error,
        error: 'No connection',
        controller: controller,
        clearOnSubmit: false,
        onSubmitted: sent.add,
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(send());
    expect(sent, ['Again']);
    expect(controller.text, 'Again');
  });

  testWidgets('canSubmit overrules the text', (tester) async {
    final sent = <String>[];
    await show(tester, CPromptInput(canSubmit: true, onSubmitted: sent.add));
    await tester.tap(send());
    expect(sent, ['']);

    await show(tester, CPromptInput(canSubmit: false, onSubmitted: sent.add));
    await tester.enterText(field, 'Uploading');
    await tester.pump();
    await tester.tap(send());
    expect(sent, ['']);
  });

  testWidgets('disabled, nothing can be written or sent', (tester) async {
    final sent = <String>[];
    await show(
      tester,
      CPromptInput(enabled: false, canSubmit: true, onSubmitted: sent.add),
    );
    await tester.tap(send());
    expect(sent, isEmpty);
    expect(tester.widget<EditableText>(field).readOnly, isTrue);
  });

  testWidgets('announces the text field and the button', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, CPromptInput(onSubmitted: (_) {}));
    expect(
      tester.getSemantics(field),
      isSemantics(isTextField: true, label: 'Message\nAsk anything'),
    );
    expect(
      tester.getSemantics(send()),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        label: 'Send message',
      ),
    );
    handle.dispose();
  });

  testWidgets('fits a narrow screen with large text and reads both ways', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await show(
        tester,
        Directionality(
          textDirection: direction,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(240, 400),
              textScaler: TextScaler.linear(2),
            ),
            child: CPromptInput(
              onSubmitted: (_) {},
              leading: [CButton('Attach', size: .sm, onPressed: () {})],
              trailing: [
                CModelSelector(
                  value: 'a',
                  onChanged: (_) {},
                  models: const [
                    COption('A model with a very long name', value: 'a'),
                  ],
                ),
                CVoiceButton(listening: false, onChanged: (_) {}),
              ],
            ),
          ),
        ),
        width: 240,
      );
      expect(tester.takeException(), isNull);
      final x = tester.getCenter(send()).dx;
      expect(x > 400, direction == TextDirection.ltr);
    }
  });

  testWidgets('shows fewer lines while the keyboard takes the room', (
    tester,
  ) async {
    Future<int?> lines(double keyboard) async {
      await show(
        tester,
        MediaQuery(
          data: MediaQueryData(
            size: const Size(800, 400),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: CPromptInput(onSubmitted: (_) {}),
        ),
      );
      return tester.widget<EditableText>(field).maxLines;
    }

    expect(await lines(0), 6);
    expect(await lines(250), 2);
  });

  testWidgets('many attachments scroll', (tester) async {
    await show(
      tester,
      CPromptInput(
        attachments: const SizedBox(height: 900),
        onSubmitted: (_) {},
      ),
    );
    expect(tester.getSize(find.byType(CPromptInput)).height, lessThan(300));
  });

  testWidgets('a closer style wins and keeps the rest', (tester) async {
    const a = CPromptInputStyle(gap: 1, box: .new(radius: .sm));
    const b = CPromptInputStyle(gap: 2, send: .new(color: .red));
    expect(
      a.merge(b),
      const CPromptInputStyle(
        gap: 2,
        box: .new(radius: .sm),
        send: .new(color: .red),
      ),
    );
  });

  testWidgets('chooses another model', (tester) async {
    final chosen = <String>[];
    await show(
      tester,
      Center(
        child: CModelSelector(
          value: 'fast',
          onChanged: chosen.add,
          models: const [
            COption('Fast', value: 'fast'),
            COption('Smart', value: 'smart', description: 'Thinks longer'),
            COption('Soon', value: 'soon', enabled: false),
          ],
        ),
      ),
    );
    final button = find.bySemanticsLabel('Model, Fast');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Thinks longer'), findsOneWidget);
    await tester.tap(find.text('Soon'));
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
    await tester.tap(find.text('Smart'));
    await tester.pumpAndSettle();
    expect(chosen, ['smart']);
    expect(find.text('Thinks longer'), findsNothing);
  });

  testWidgets('voice input is a toggle', (tester) async {
    final handle = tester.ensureSemantics();
    final changes = <bool>[];
    for (final listening in [false, true]) {
      await show(
        tester,
        Center(
          child: CVoiceButton(
            listening: listening,
            level: 2,
            onChanged: changes.add,
          ),
        ),
      );
      final button = find.bySemanticsLabel('Voice input');
      expect(
        tester.getSemantics(button),
        isSemantics(
          isButton: true,
          hasToggledState: true,
          isToggled: listening,
          hasTapAction: true,
        ),
      );
      await tester.tap(button);
    }
    expect(changes, [true, false]);
    handle.dispose();
  });

  testWidgets('grows and shrinks with the text', (tester) async {
    double height() => tester.getSize(find.byType(CPromptInput)).height;
    for (final still in [false, true]) {
      await show(
        tester,
        MediaQuery(
          key: ValueKey(still),
          data: MediaQueryData(
            size: const Size(800, 600),
            disableAnimations: still,
          ),
          child: CPromptInput(onSubmitted: (_) {}),
        ),
      );
      final low = height();
      await tester.enterText(field, 'One\nTwo\nThree');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final between = height();
      await tester.pumpAndSettle();
      final high = height();
      expect(high, greaterThan(low + 40));
      expect(between, still ? high : inExclusiveRange(low, high));
      await tester.enterText(field, '');
      await tester.pumpAndSettle();
      expect(height(), low);
    }
  });

  testWidgets('attachments fold in and out, and give the focus back', (
    tester,
  ) async {
    var attached = false;
    late StateSetter change;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          change = setState;
          return CPromptInput(
            onSubmitted: (_) {},
            attachments: attached
                ? CAttachments(
                    children: [
                      CAttachment(
                        'notes.txt',
                        key: const ValueKey(1),
                        onRemove: () => setState(() => attached = false),
                      ),
                    ],
                  )
                : null,
          );
        },
      ),
    );
    double height() => tester.getSize(find.byType(CPromptInput)).height;
    final low = height();
    change(() => attached = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final between = height();
    await tester.pumpAndSettle();
    expect(between, inExclusiveRange(low, height()));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(attached, isFalse);
    expect(find.text('notes.txt'), findsOneWidget);
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('notes.txt'), findsNothing);
    expect(height(), low);
  }, variant: desktop);

  testWidgets('send turns into stop without losing the focus', (tester) async {
    Widget input(CPromptStatus status) => CPromptInput(
      status: status,
      canSubmit: true,
      onSubmitted: (_) {},
      onStop: () {},
    );
    await show(tester, input(.ready));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpWidget(
      CApp(
        home: Center(child: SizedBox(width: 400, child: input(.streaming))),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);
    expect(FocusManager.instance.primaryFocus!.debugLabel, 'Send');
    await tester.pumpAndSettle();
    expect(stop(), findsOneWidget);
  }, variant: desktop);

  testWidgets('voice feedback follows the level, unless motion is reduced', (
    tester,
  ) async {
    Widget voice(double level, {bool still = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Center(
        child: CVoiceButton(listening: true, level: level, onChanged: (_) {}),
      ),
    );
    await show(tester, voice(0));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(
      CApp(
        home: Center(child: SizedBox(width: 400, child: voice(1))),
      ),
    );
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await show(tester, voice(.2, still: true));
    await tester.pumpWidget(
      CApp(
        home: Center(
          child: SizedBox(width: 400, child: voice(.9, still: true)),
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });
}
