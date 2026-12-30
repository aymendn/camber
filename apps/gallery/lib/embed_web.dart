import 'dart:js_interop';

import 'package:camber_gallery/settings.dart';

@JS('camberEmbed')
external _Host? get _host;

extension type _Host(JSObject _) implements JSObject {
  external void listen(JSFunction? callback);
  external void report(int height, JSBoolean passScroll);
  external void ready();
}

class EmbedBridge {
  void connect(GallerySettings settings) {
    _host?.listen(
      ((JSString? mode, JSString? accent, JSNumber? radius) {
        settings.applyEmbedTheme(
          mode: mode?.toDart,
          accent: accent?.toDart,
          radius: radius?.toDartDouble,
        );
      }).toJS,
    );
  }

  void report(int height, {required bool passScroll}) =>
      _host?.report(height, passScroll.toJS);
  void ready() => _host?.ready();
  void dispose() => _host?.listen(null);
}
