import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/embed.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/logo.dart';
import 'package:camber_gallery/navigation.g.dart';
import 'package:camber_gallery/pages/components.dart';
import 'package:camber_gallery/pages/overview.dart';
import 'package:camber_gallery/pages/screens.dart';
import 'package:camber_gallery/pages/showcase.dart';
import 'package:camber_gallery/pages/theming.dart';
import 'package:camber_gallery/theme_panel.dart';
import 'package:camber_gallery/url_stub.dart'
    if (dart.library.js_interop) 'package:camber_gallery/url_web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

const List<GalleryPage> _guides = [
  overviewPage,
  screensPage,
  theming,
  tokensPage,
];

final List<GalleryPage> galleryPages = [..._guides, ...componentPages];

final Map<String, GalleryPage> _byId = {
  for (final page in galleryPages) page.id: page,
};

/// The list of pages, the open page and the theme panel.
class GalleryShell extends StatefulWidget {
  const new({this.parameters, super.key});

  final Map<String, String>? parameters;

  @override
  State<GalleryShell> createState() => _GalleryShellState();
}

class _GalleryShellState extends State<GalleryShell> {
  late final Map<String, String> _query =
      widget.parameters ?? Uri.base.queryParameters;
  late GalleryPage _page = [...galleryPages, showcasePage].firstWhere(
    (page) => page.id == _query['c'],
    orElse: () => galleryPages.first,
  );

  void _open(GalleryPage page) {
    setState(() => _page = page);
    showInUrl(page.id);
  }

  @override
  Widget build(BuildContext context) {
    if (_query['embed'] == '1' || _page == showcasePage) {
      return GalleryEmbed(
        page: _page,
        openSheet: _page.id == 'sheet' && _query['open'] == '1',
        demo: int.tryParse(_query['demo'] ?? ''),
      );
    }
    final colors = CTheme.of(context).colors;
    final width = MediaQuery.sizeOf(context).width;
    final page = _PageView(key: ValueKey(_page.id), page: _page);
    const line = CSeparator(axis: Axis.vertical);

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        // Keeps the field being edited above the keyboard.
        child: Padding(
          padding: MediaQuery.viewInsetsOf(context),
          child: width < 760
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 12, 4),
                      child: Row(
                        children: [
                          CButton.icon(
                            DemoIcon.menu.widget,
                            label: 'Browse components',
                            size: .sm,
                            onPressed: () async {
                              final selected = await CDrawer.show<GalleryPage>(
                                context,
                                builder: (context) => CDrawer(
                                  title: 'Playground',
                                  childScrolls: true,
                                  child: _Browser(
                                    current: _page,
                                    onOpen: (item) =>
                                        Navigator.pop(context, item),
                                  ),
                                ),
                              );
                              if (mounted && selected != null) _open(selected);
                            },
                          ),
                          const Expanded(child: _Brand()),
                          const _GitHubButton(iconOnly: true),
                          const _ThemeButton(),
                        ],
                      ),
                    ),
                    Expanded(child: page),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 216,
                      child: _Sidebar(current: _page, onOpen: _open),
                    ),
                    line,
                    Expanded(child: page),
                    if (width >= 1080) ...[
                      line,
                      const SizedBox(
                        width: 300,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(20),
                          child: ThemePanel(),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// The logo, and the way back to the landing page on the web.
class _Brand extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (kIsWeb)
        CButton.icon(
          DemoIcon.back.widget,
          size: CSize.sm,
          label: 'Back to the home page',
          // The gallery is published one level below the landing page.
          onPressed: () =>
              launchUrl(Uri.base.resolve('../'), webOnlyWindowName: '_self'),
        ),
      const Flexible(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: FittedBox(fit: BoxFit.scaleDown, child: Logo()),
        ),
      ),
    ],
  );
}

class _GitHubButton extends StatelessWidget {
  const new({this.iconOnly = false});

  final bool iconOnly;

  static Future<void> _open() =>
      launchUrl(Uri.parse('https://github.com/aymendn/camber'));

  @override
  Widget build(BuildContext context) => iconOnly
      ? CButton.icon(
          DemoIcon.github.widget,
          size: CSize.sm,
          label: 'GitHub',
          onPressed: _open,
        )
      : CButton(
          'GitHub',
          size: CSize.sm,
          expand: true,
          leading: DemoIcon.github.widget,
          onPressed: _open,
          variant: .soft,
        );
}

/// Opens the theme panel where there is no room to always show it.
class _ThemeButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CButton.icon(
    DemoIcon.palette.widget,
    size: CSize.sm,
    label: 'Theme',
    onPressed: () => CSheet.show<void>(
      context,
      // Leaves the page in view, to see it change.
      barrier: CSheetBarrier.none,
      detents: const [.fraction(.5), .fit],
      builder: (context) => CSheet(
        title: 'Theme',
        actions: [CButton('Done', onPressed: () => Navigator.pop(context))],
        child: const ThemePanel(),
      ),
    ),
  );
}

class _Sidebar extends StatelessWidget {
  const new({required this.current, required this.onOpen});

  final GalleryPage current;
  final ValueChanged<GalleryPage> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SizedBox(height: 40, child: _Brand()),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: _Browser(current: current, onOpen: onOpen),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 4,
            children: [
              const Expanded(child: _GitHubButton()),
              if (MediaQuery.sizeOf(context).width < 1080) const _ThemeButton(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Browser extends StatefulWidget {
  const new({required this.current, required this.onOpen});
  final GalleryPage current;
  final ValueChanged<GalleryPage> onOpen;
  @override
  State<_Browser> createState() => _BrowserState();
}

class _BrowserState extends State<_Browser> {
  String _query = '';
  final GlobalKey _selected = GlobalKey();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selected.currentContext case final context?) {
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final sections = <Widget>[];
    for (final group in navigation) {
      final pages = [
        for (final id in group.ids)
          if (group.title.toLowerCase().contains(_query) ||
              _byId[id]!.matches(_query))
            _byId[id]!,
      ];
      if (pages.isEmpty) continue;
      final active = pages.contains(widget.current);
      sections.add(
        Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 20, 10, 6),
            child: Row(
              spacing: 9,
              children: [
                CustomPaint(
                  size: const Size.square(17),
                  painter: LineIconPainter(
                    group.icon,
                    active ? theme.colors.accent : theme.colors.muted,
                  ),
                ),
                Expanded(
                  child: Text(
                    group.title,
                    style: theme.text.sm.medium.copyWith(
                      color: theme.colors.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      for (final page in pages) {
        sections.add(
          _SidebarItem(
            key: page == widget.current ? _selected : ValueKey(page.id),
            title: page.title,
            selected: page == widget.current,
            onPressed: () => widget.onOpen(page),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CTextField.search(
          placeholder: 'Search',
          onChanged: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sections.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No results'),
                  ),
                ...sections,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const new({
    required this.title,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String title;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    return CPressable(
      onPressed: onPressed,
      selected: selected,
      builder: (context, state) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(36, 7, 8, 7),
        decoration: ShapeDecoration(
          color: Color.lerp(
            colors.fill.withValues(alpha: 0),
            colors.fill,
            selected || state.focus > .5 ? 1 : state.hover.clamp(0, 1),
          ),
          shape: CShape(theme.radius / 2),
        ),
        child: Text(
          title,
          style: theme.text.sm.medium.copyWith(
            color: selected ? colors.foreground : colors.muted,
          ),
        ),
      ),
    );
  }
}

class _PageView extends StatelessWidget {
  const new({required this.page, super.key});

  final GalleryPage page;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 60),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: page.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(page.title, style: theme.text.xxl.semibold.themed(context)),
              const SizedBox(height: 4),
              Text(page.summary, style: TextStyle(color: theme.colors.muted)),
              const SizedBox(height: 32),
              if (page.playground case final playground?) ...[
                playground(context),
                const SizedBox(height: 40),
              ],
              page.builder(context),
            ],
          ),
        ),
      ),
    );
  }
}

extension on TextStyle {
  TextStyle themed(BuildContext context) =>
      copyWith(color: CTheme.of(context).colors.foreground);
}
