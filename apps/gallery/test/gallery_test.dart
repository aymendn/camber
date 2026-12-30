import 'package:camber/camber.dart';
import 'package:camber_gallery/gallery_page.dart';
import 'package:camber_gallery/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('options change the theme, direction and text size', (
    tester,
  ) async {
    await tester.pumpWidget(const GalleryApp());
    BuildContext page() => tester.element(find.byType(GalleryPage));

    expect(CamberTheme.of(page()), const CamberThemeData.dark());
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(CamberTheme.of(page()), const CamberThemeData.light());

    await tester.tap(find.text('Large text'));
    await tester.pump();
    expect(MediaQuery.textScalerOf(page()).scale(10), 20);

    await tester.tap(find.text('Right to left'));
    await tester.pump();
    expect(Directionality.of(page()), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });
}
