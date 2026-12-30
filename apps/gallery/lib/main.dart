import 'package:camber/camber.dart';
import 'package:camber_gallery/settings.dart';
import 'package:camber_gallery/shell.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const new({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  final _settings = GallerySettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Camber',
    color: const Color(0xFF0A0A0B),
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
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
              controller: _settings.themes,
              transition: _settings.transition,
              child: child!,
            ),
          ),
        ),
        child: child,
      ),
    ),
    home: const GalleryShell(),
  );
}
