import 'package:camber/camber.dart';
import 'package:camber_desktop/camber_desktop.dart';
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
              child: CWindow.supported
                  ? _DesktopGallery(child: child!)
                  : child!,
            ),
          ),
        ),
        child: child,
      ),
    ),
    home: GalleryShell(parameters: widget.parameters),
  );
}

class _DesktopGallery extends StatefulWidget {
  const new({required this.child});
  final Widget child;

  @override
  State<_DesktopGallery> createState() => _DesktopGalleryState();
}

class _DesktopGalleryState extends State<_DesktopGallery> {
  bool _integrated = true;
  bool _visible = true;
  bool _editing = false;
  double _x = 16;
  double _y = 17;

  @override
  Widget build(BuildContext context) => CWindow(
    titleBar: _integrated
        ? CTitleBar.integrated(
            trafficLightOffset: Offset(_x, _y),
            visible: _visible,
          )
        : null,
    child: ColoredBox(
      color: CTheme.of(context).colors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _integrated ? (14 + 2 * _y).clamp(44, 80) : 44,
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                if (_integrated && _visible) SizedBox(width: _x + 72),
                const Expanded(
                  child: CWindowDragRegion(child: SizedBox.expand()),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: CButton(
                    _editing ? 'Done' : 'Window controls',
                    size: CSize.sm,
                    onPressed: () => setState(() => _editing = !_editing),
                  ),
                ),
              ],
            ),
          ),
          if (_editing)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 24,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 180,
                    child: CSwitch(
                      label: 'Integrated',
                      value: _integrated,
                      onChanged: (v) => setState(() => _integrated = v),
                    ),
                  ),
                  if (_integrated) ...[
                    SizedBox(
                      width: 180,
                      child: CSwitch(
                        label: 'Traffic lights',
                        value: _visible,
                        onChanged: (v) => setState(() => _visible = v),
                      ),
                    ),
                    if (_visible) ...[
                      SizedBox(
                        width: 200,
                        child: CSlider(
                          label: 'Left inset',
                          value: _x,
                          min: 4,
                          max: 64,
                          divisions: 60,
                          onChanged: (v) => setState(() => _x = v),
                        ),
                      ),
                      SizedBox(
                        width: 200,
                        child: CSlider(
                          label: 'Top inset',
                          value: _y,
                          min: 12,
                          max: 32,
                          divisions: 20,
                          onChanged: (v) => setState(() => _y = v),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          const CSeparator(),
          Expanded(child: widget.child),
        ],
      ),
    ),
  );
}
