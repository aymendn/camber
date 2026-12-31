import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/main.dart';

void main() {
  testWidgets('the example goes all the way through', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ExampleApp());

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Choose a country'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'me@example.com');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsNothing);

    await tester.tap(find.text('Choose one'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japan'));
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsOneWidget);
    expect(find.text('Choose a country'), findsNothing);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final page = tester.element(find.text('Japan'));
    expect(CTheme.of(page).brightness, Brightness.dark);

    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CSpinner), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Account created'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('Account created'), findsNothing);
  });
}
