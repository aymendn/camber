import 'package:camber_ai/camber_ai.dart';
import 'package:camber_gallery/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('attach, stop, retry and finish a reply on a phone', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const GalleryApp(parameters: {'c': 'ai', 'embed': '1', 'demo': '0'}),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attach sample'));
    await tester.pumpAndSettle();
    expect(find.byType(CAttachment), findsOneWidget);
    await tester.tap(find.text('Show code'));
    await tester.pump(const Duration(milliseconds: 300));
    CPromptInput composer() => tester.widget(find.byType(CPromptInput));
    expect(composer().status, CPromptStatus.streaming);
    await tester.tap(find.bySemanticsLabel('Stop response'));
    await tester.pumpAndSettle();
    expect(composer().status, CPromptStatus.ready);
    expect(find.byType(CAttachment), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byType(CCodeBlock), findsOneWidget);
    expect(find.byType(CMessage), findsNWidgets(2));
  });

  testWidgets('approval, artifact and voice examples stay interactive', (
    tester,
  ) async {
    Future<void> open(String index) async {
      await tester.pumpWidget(
        GalleryApp(
          key: ValueKey(index),
          parameters: {'c': 'ai', 'embed': '1', 'demo': index},
        ),
      );
      await tester.pumpAndSettle();
    }

    await open('1');
    await tester.tap(find.text('Deny'));
    await tester.pumpAndSettle();
    expect(find.text('Denied'), findsOneWidget);
    await tester.tap(find.text('Reset example'));
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsOneWidget);

    await open('2');
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();
    expect(find.byType(CCodeBlock), findsOneWidget);

    await open('3');
    await tester.tap(find.byType(CVoiceButton));
    await tester.pumpAndSettle();
    expect(find.text('Listening'), findsOneWidget);
  });
}
