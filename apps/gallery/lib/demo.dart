import 'package:camber/camber.dart';
import 'package:camber_gallery/code_block.dart';
import 'package:camber_gallery/playground.dart';
import 'package:flutter/widgets.dart';

/// A page of the gallery. Open it directly with `?c=<id>` on the web.
class GalleryPage {
  const new({
    required this.id,
    required this.title,
    required this.summary,
    required this.builder,
    this.playground,
    this.maxWidth = 680,
    this.keywords = '',
  });

  final String id;
  final String title;
  final String summary;
  final WidgetBuilder builder;

  /// The component with controls, above the examples. The docs don't show it.
  final Playground Function(BuildContext context)? playground;

  final double maxWidth;

  /// Other words people search for.
  final String keywords;

  /// Whether the page has something to do with a lowercase [query].
  bool matches(String query) =>
      '$title $summary $keywords'.toLowerCase().contains(query);
}

/// One example with its title and, optionally, its code.
class Demo extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.note,
    this.code,
    super.key,
  });

  final String title;
  final String? note;
  final String? code;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final note = this.note;
    final code = this.code;
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (note != null)
            Text(note, style: theme.text.sm.copyWith(color: colors.muted)),
          const SizedBox(height: 12),
          child,
          if (code != null) ...[const SizedBox(height: 12), CodeBlock(code)],
        ],
      ),
    );
  }
}

/// The examples of a page, below each other.
Widget demos(List<Widget> children) =>
    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);

/// The name of an enum value, for showing it.
String titleOf(Enum value) => value.name.replaceFirstMapped(
  RegExp('^.'),
  (match) => match[0]!.toUpperCase(),
);

/// The colors that mean something, by name.
const Map<String, CColor> meanings = {
  'Neutral': CColor.neutral,
  'Accent': CColor.accent,
  'Success': CColor.success,
  'Warning': CColor.warning,
  'Danger': CColor.danger,
};

/// Examples next to each other, wrapping when there is no room.
class DemoRow extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}

/// Holds a value for a demo.
class Stateful<T> extends StatefulWidget {
  const new({required this.initial, required this.builder, super.key});

  final T initial;
  final Widget Function(T value, ValueChanged<T> onChanged) builder;

  @override
  State<Stateful<T>> createState() => _StatefulState<T>();
}

class _StatefulState<T> extends State<Stateful<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (value) => setState(() => _value = value));
}

/// A small app in a frame, with its own pages.
class Phone extends StatefulWidget {
  const new({
    required this.child,
    this.height = 420,
    this.width = 350,
    super.key,
  });

  final Widget child;

  /// The most it takes. Narrow screens get less.
  final double width;
  final double height;

  @override
  State<Phone> createState() => _PhoneState();
}

class _PhoneState extends State<Phone> {
  final _navigator = GlobalKey<NavigatorState>();
  late final ValueNotifier<Widget> _child = ValueNotifier(widget.child);

  @override
  void didUpdateWidget(Phone oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The page is below this widget, and may not rebuild during its build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _child.value = widget.child;
    });
  }

  @override
  void dispose() {
    _child.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(
        constraints.constrainWidth(widget.width),
        widget.height,
      );
      return Center(
        child: Container(
          width: size.width,
          height: size.height,
          decoration: ShapeDecoration(
            shape: const CShape(32),
            shadows: CTheme.of(context).shadows.overlay,
          ),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(32),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: size,
                padding: const EdgeInsets.symmetric(vertical: 8),
                viewInsets: EdgeInsets.zero,
              ),
              child: NavigatorPopHandler<void>(
                onPopWithResult: (_) => _navigator.currentState!.maybePop(),
                child: Navigator(
                  key: _navigator,
                  onGenerateRoute: (settings) => CPageRoute<void>(
                    settings: settings,
                    // A builder, so the page changes with its parent.
                    builder: (_) => ValueListenableBuilder(
                      valueListenable: _child,
                      builder: (_, child, _) => child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A color to pick. A null [color] stands for no color.
class Swatch extends StatelessWidget {
  const new({
    required this.name,
    required this.color,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String name;
  final Color? color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final muted = CTheme.of(context).colors.muted;
    final color = this.color;
    return CPressable(
      onPressed: onPressed,
      semanticLabel: name,
      selected: selected,
      builder: (context, state) => SizedBox.square(
        dimension: 44,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 2,
                color: selected || state.focus > .5
                    ? color ?? muted
                    : const Color(0x00000000),
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: color == null ? Border.all(color: muted) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
