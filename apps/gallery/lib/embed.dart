import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/embed_stub.dart'
    if (dart.library.js_interop) 'package:camber_gallery/embed_web.dart';
import 'package:camber_gallery/settings.dart';
import 'package:flutter/widgets.dart';

/// The gallery body without navigation, sized to its contents.
class GalleryEmbed extends StatefulWidget {
  const new({
    required this.page,
    required this.demo,
    this.openSheet = false,
    super.key,
  });

  final GalleryPage page;
  final int? demo;
  final bool openSheet;

  @override
  State<GalleryEmbed> createState() => _GalleryEmbedState();
}

class _GalleryEmbedState extends State<GalleryEmbed> {
  final GlobalKey _content = GlobalKey();
  final _bridge = EmbedBridge();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _bridge.connect(GallerySettings.of(context));
      _measure();
      _bridge.ready();
    });
  }

  void _measure() {
    if (!mounted) return;
    final height = _content.currentContext!.size!.height.ceil();
    _bridge.report(
      height,
      passScroll:
          height <= MediaQuery.sizeOf(context).height.ceil() &&
          ModalRoute.isCurrentOf(context) == true,
    );
  }

  @override
  void dispose() {
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A route or viewport change can change who should handle a drag.
    ModalRoute.isCurrentOf(context);
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final body = widget.page.builder(context);
    final index = widget.demo;
    final single =
        body is Column &&
        index != null &&
        index >= 0 &&
        index < body.children.length;
    // An overlay lives inside the iframe. Leave room for it even if
    // the only content in the example is its trigger.
    final minimum = switch (widget.page.id) {
      'sheet' ||
      'date-field' ||
      'time-field' ||
      'select' ||
      'form' ||
      'drawer' => 460.0,
      'menu' || 'popover' || 'dialog' || 'autocomplete' => 320.0,
      'toast' || 'tooltip' || 'code-field' => 220.0,
      _ => 0.0,
    };
    return ColoredBox(
      color: CTheme.of(context).colors.background,
      child: SafeArea(
        child: SingleChildScrollView(
          child: NotificationListener<SizeChangedLayoutNotification>(
            onNotification: (_) {
              WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
              return true;
            },
            child: SizeChangedLayoutNotifier(
              child: Container(
                key: _content,
                constraints: BoxConstraints(minHeight: minimum),
                padding: const EdgeInsets.all(16),
                child: single
                    ? _Example(
                        body.children[index],
                        openSheet: widget.openSheet,
                        sheet: widget.page.id == 'sheet',
                      )
                    : body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Example extends StatelessWidget {
  const new(this.item, {required this.openSheet, required this.sheet});
  final Widget item;
  final bool openSheet;
  final bool sheet;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    if (item is Demo) return item.child;
    // Sheet examples wrap Demo to bind the opener to the local context.
    if (sheet && item is StatelessWidget) {
      final demo = item.build(context);
      if (demo is Demo) {
        if (demo.child case Align(child: CButton(:final onPressed))
            when openSheet) {
          return _InitiallyOpen(open: onPressed, child: demo.child);
        }
        return demo.child;
      }
    }
    return item;
  }
}

class _InitiallyOpen extends StatefulWidget {
  const new({required this.open, required this.child});

  final VoidCallback? open;
  final Widget child;

  @override
  State<_InitiallyOpen> createState() => _InitiallyOpenState();
}

class _InitiallyOpenState extends State<_InitiallyOpen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.open?.call();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
