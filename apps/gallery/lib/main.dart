import 'package:camber/camber.dart';
import 'package:camber_gallery/settings.dart';
import 'package:camber_gallery/shell.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const new({this.parameters, super.key});

  final Map<String, String>? parameters;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late final _settings = GallerySettings(parameters: widget.parameters);

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Camber Gallery',
    color: const Color(0xFF0A0A0B),
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: CPageRoute.from,
    builder: (context, child) => SettingsScope(
      notifier: _settings,
      child: ListenableBuilder(
        listenable: _settings,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: _settings.largeText
                ? const TextScaler.linear(1.6)
                : null,
          ),
          child: Directionality(
            textDirection: _settings.rtl
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: CThemeRoot(
              theme: _settings.theme,
              mode: _settings.mode,
              onModeChanged: (mode) => _settings.mode = mode,
              transition: _settings.currentTransition,
              child: child!,
            ),
          ),
        ),
        child: child,
      ),
    ),
    home: GalleryShell(parameters: widget.parameters),
  );
}
