import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// A page of the gallery. Open it directly with `?c=<id>` on the web.
class GalleryPage {
  const new({
    required this.id,
    required this.title,
    required this.summary,
    required this.builder,
  });

  final String id;
  final String title;
  final String summary;
  final WidgetBuilder builder;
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
          if (code != null) ...[
            const SizedBox(height: 12),
            CCard(
              variant: .filled,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  code,
                  textDirection: TextDirection.ltr,
                  style: theme.text.xs.copyWith(
                    fontFamily: 'Roboto Mono',
                    height: 1.6,
                    color: colors.foreground,
                  ),
                ),
              ),
            ),
          ],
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
  const new({required this.child, this.height = 420, super.key});

  final Widget child;
  final double height;

  @override
  State<Phone> createState() => _PhoneState();
}

class _PhoneState extends State<Phone> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 350,
      height: widget.height,
      decoration: ShapeDecoration(
        shape: const CShape(32),
        shadows: CTheme.of(context).shadows.overlay,
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(32),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: Size(350, widget.height),
            padding: const EdgeInsets.symmetric(vertical: 8),
            viewInsets: EdgeInsets.zero,
          ),
          child: NavigatorPopHandler<void>(
            onPopWithResult: (_) => _navigator.currentState!.maybePop(),
            child: Navigator(
              key: _navigator,
              onGenerateRoute: (settings) => CPageRoute<void>(
                settings: settings,
                builder: (_) => widget.child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
