# camber_desktop

Add this Flutter plugin as a dependency and rebuild the macOS app. Flutter
registers it automatically. No Runner edits are required.

```dart
import 'package:camber_desktop/camber_desktop.dart';

CWindow(
  titleBar: const CTitleBar.integrated(trafficLightOffset: Offset(16, 17)),
  child: app,
)
```

Mount one CWindow per host window. Leave space for the native buttons in
your layout. The offset measures the close button's top-left corner in
logical pixels. Set visible to false to hide all three buttons. Wrap empty
toolbar space in CWindowDragRegion to drag the window.

Passing null for titleBar or removing CWindow restores the original chrome.
Other platforms render the child unchanged. AppKit manages full-screen
transitions. Custom positioning relies on the AppKit title bar view hierarchy
and should be checked on each supported macOS version.

Double-click a drag region to zoom or restore the window on the current desktop.
The green button retains its native fullscreen behavior.

## Native checks

Run in a logged-in macOS session from the package directory. This opens a
temporary AppKit window and checks all three controls across resize, zoom,
restore, and visibility changes.

```sh
swiftc macos/camber_desktop/Sources/camber_desktop/WindowChrome.swift test/macos/main.swift -o "$TMPDIR/camber-window-check"
"$TMPDIR/camber-window-check"
```
