import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/embed.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/logo.dart';
import 'package:camber_gallery/pages/components.dart';
import 'package:camber_gallery/pages/overview.dart';
import 'package:camber_gallery/pages/showcase.dart';
import 'package:camber_gallery/pages/theming.dart';
import 'package:camber_gallery/theme_panel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

const List<GalleryPage> _guides = [overviewPage, theming, tokensPage];

final List<GalleryPage> galleryPages = [..._guides, ...componentPages];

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

  void _open(GalleryPage page) => setState(() => _page = page);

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
                    const Padding(
                      padding: EdgeInsets.fromLTRB(12, 12, 12, 4),
                      child: Row(
                        children: [
                          Expanded(child: _Brand()),
                          _GitHubButton(iconOnly: true),
                          _ThemeButton(),
                        ],
                      ),
                    ),
                    CTabs<String>(
                      variant: CTabsVariant.secondary,
                      value: _page.id,
                      onChanged: (id) =>
                          _open(galleryPages.firstWhere((p) => p.id == id)),
                      tabs: [
                        for (final page in galleryPages)
                          CTab(value: page.id, child: Text(page.title)),
                      ],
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
          variant: CButtonVariant.ghost,
          size: CSize.sm,
          semanticLabel: 'Back to the home page',
          icon: DemoIcon.back.widget,
          // The gallery is published one level below the landing page.
          onPressed: () =>
              launchUrl(Uri.base.resolve('../'), webOnlyWindowName: '_self'),
        ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Logo(),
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
          variant: CButtonVariant.ghost,
          size: CSize.sm,
          semanticLabel: 'GitHub',
          icon: DemoIcon.github.widget,
          onPressed: _open,
        )
      : CButton(
          variant: CButtonVariant.tertiary,
          size: CSize.sm,
          expand: true,
          leading: DemoIcon.github.widget,
          onPressed: _open,
          child: const Text('GitHub'),
        );
}

/// Opens the theme panel where there is no room to always show it.
class _ThemeButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CButton.icon(
    variant: CButtonVariant.ghost,
    size: CSize.sm,
    semanticLabel: 'Theme',
    icon: DemoIcon.palette.widget,
    onPressed: () => showCSheet<void>(
      context: context,
      // Leaves the page in view, to see it change.
      barrier: CSheetBarrier.none,
      detents: const [.fraction(.5), .fit],
      builder: (context) => CSheet(
        title: const Text('Theme'),
        actions: [
          CButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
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
    final theme = CTheme.of(context);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 6),
      child: Text(
        text,
        style: theme.typography.xs.medium.copyWith(color: theme.colors.muted),
      ),
    );
    Widget item(GalleryPage page) => _SidebarItem(
      title: page.title,
      selected: page == current,
      onPressed: () => onOpen(page),
    );
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SizedBox(height: 40, child: _Brand()),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              heading('Foundation'),
              for (final page in _guides) item(page),
              heading('Components'),
              for (final page in componentPages) item(page),
            ],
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

class _SidebarItem extends StatelessWidget {
  const new({
    required this.title,
    required this.selected,
    required this.onPressed,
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: ShapeDecoration(
          color: Color.lerp(
            colors.fill.withValues(alpha: 0),
            colors.fill,
            selected || state.focus > .5 ? 1 : state.hover.clamp(0, 1),
          ),
          shape: CShape(theme.radii.lg),
        ),
        child: Text(
          title,
          style: theme.typography.sm.medium.copyWith(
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
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                page.title,
                style: theme.typography.xxl.semibold.themed(context),
              ),
              const SizedBox(height: 4),
              Text(page.summary, style: TextStyle(color: theme.colors.muted)),
              const SizedBox(height: 32),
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
