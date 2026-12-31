import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const red = Color(0xFFE11D48);

/// The context of the page, from the last [pumpPage].
late BuildContext page;

Future<void> pumpPage(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(400, 800),
  CThemeData? theme,
  CThemeMode mode = CThemeMode.light,
  bool still = false,
  TextDirection direction = TextDirection.ltr,
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: red,
      pageRouteBuilder: CPageRoute.from,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: still, padding: padding),
        child: Directionality(
          textDirection: direction,
          child: CTheme(data: theme, mode: mode, child: child!),
        ),
      ),
      home: Builder(
        builder: (context) {
          page = context;
          return child;
        },
      ),
    ),
  );
}

/// Keeps a value, the way a page does.
class Held<T> extends StatefulWidget {
  const new(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<Held<T>> createState() => _HeldState<T>();
}

class _HeldState<T> extends State<Held<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}
