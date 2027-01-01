import 'package:camber_desktop/camber_desktop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('updates native controls and restores the window', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    const channel = MethodChannel('camber_desktop/window');
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });
    try {
      const child = CWindowDragRegion(child: SizedBox.expand());
      await tester.pumpWidget(
        const CWindow(titleBar: CTitleBar.integrated(), child: child),
      );
      expect(calls.single.arguments, {'x': 16.0, 'y': 17.0, 'visible': true});
      await tester.tap(find.byType(CWindowDragRegion));
      await tester.pumpWidget(
        const CWindow(
          titleBar: CTitleBar.integrated(visible: false),
          child: child,
        ),
      );
      await tester.pumpWidget(const SizedBox());
      expect(calls.map((call) => call.method), [
        'integrate',
        'drag',
        'integrate',
        'restore',
      ]);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
