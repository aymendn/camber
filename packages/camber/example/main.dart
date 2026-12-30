import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const new({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final _themes = CThemeController();

  @override
  void dispose() {
    _themes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: const Color(0xFF2954F5),
    builder: (context, _) => CThemeRoot(
      controller: _themes,
      child: Builder(
        builder: (context) => ColoredBox(
          color: CTheme.of(context).colors.background,
          child: Center(
            child: CButton(
              onPressed: () => _themes.mode = CThemeMode.dark,
              child: const Text('Go dark'),
            ),
          ),
        ),
      ),
    ),
  );
}
