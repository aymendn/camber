part of '../camber_charts.dart';

/// Crossfade when swapping chart widget types in one slot.
/// Use distinct keys when both children have the same runtime type.
class CChartSwitcher extends StatelessWidget {
  /// Keeps the incoming chart interactive throughout the transition.
  const new({required this.child, super.key});

  /// The current chart.
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final spring = CSpring.move.resolve(CTheme.of(context).motion);
    if (spring.ms == 0 || MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSwitcher(
      duration: Duration(milliseconds: spring.ms),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, old) => Stack(
        fit: StackFit.passthrough,
        alignment: Alignment.center,
        children: [
          // The same wrappers on both sides keep the state of a chart, such as
          // its hidden series, while it fades out.
          for (final item in [...old, ?current])
            Positioned(
              key: item.key,
              left: item == current ? null : 0,
              top: item == current ? null : 0,
              right: item == current ? null : 0,
              bottom: item == current ? null : 0,
              child: ExcludeFocus(
                excluding: item != current,
                child: ExcludeSemantics(
                  excluding: item != current,
                  child: IgnorePointer(ignoring: item != current, child: item),
                ),
              ),
            ),
        ],
      ),
      // Without a key of its own, AnimatedSwitcher drops an outgoing chart of
      // another type instead of fading it.
      child: KeyedSubtree(
        key: ValueKey((child.runtimeType, child.key)),
        child: child,
      ),
    );
  }
}

// Filtering lives above the scale calculation, so hidden values cannot
// influence axis bounds, stacked totals or inspection.
class _Visibility extends StatefulWidget {
  const new({required this.ids, required this.enabled, required this.builder});
  final List<String> ids;
  final bool enabled;
  final Widget Function(Set<String>, ValueChanged<String>) builder;
  @override
  State<_Visibility> createState() => _VisibilityState();
}

class _VisibilityState extends State<_Visibility> {
  final hidden = <String>{};
  @override
  void didUpdateWidget(_Visibility oldWidget) {
    super.didUpdateWidget(oldWidget);
    hidden.retainAll(widget.ids);
    if (!widget.enabled || widget.ids.every(hidden.contains)) hidden.clear();
  }

  @override
  Widget build(BuildContext context) => widget.builder(hidden, (id) {
    setState(() {
      if (!hidden.remove(id) &&
          widget.ids.where((k) => !hidden.contains(k)).length > 1) {
        hidden.add(id);
      }
    });
  });
}

Widget _key(
  CThemeValues theme,
  CChartStyle style,
  List<String> ids,
  List<String> labels,
  List<Color> colors,
  Set<String> hidden,
  ValueChanged<String> toggle,
) => Wrap(
  alignment: WrapAlignment.center,
  spacing: 4,
  runSpacing: 4,
  children: [
    for (final (i, id) in ids.indexed)
      CPressable(
        key: ValueKey(id),
        selected: !hidden.contains(id),
        onPressed: () => toggle(id),
        builder: (context, state) => CSurface(
          style: CPartStyle.merge(
            CPartStyle(text: theme.text.sm),
            style.legend,
          )!,
          state: state,
          child: Opacity(
            opacity: hidden.contains(id) ? .48 : 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors[i],
                    borderRadius: BorderRadius.circular(theme.corner(.sm)),
                  ),
                  child: const SizedBox.square(dimension: 9),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    labels[i],
                    style: hidden.contains(id)
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
  ],
);

class _Formats {
  new(BuildContext context, CChartStyle style) {
    final requested =
        style.locale ??
        Localizations.maybeLocaleOf(context)?.toString() ??
        'en';
    locale = Intl.verifiedLocale(
      requested,
      NumberFormat.localeExists,
      onFailure: (_) => 'en',
    )!;
  }
  late final String locale;
  late final decimal = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = 6;
  late final scientific = NumberFormat.scientificPattern(locale)
    ..maximumFractionDigits = 3;
  late final percent = NumberFormat.decimalPercentPattern(
    locale: locale,
    decimalDigits: 1,
  );
  String number(num n) => n != 0 && (n.abs() < .0001 || n.abs() >= 1e9)
      ? scientific.format(n)
      : decimal.format(n);

  String Function(Object) domain(Iterable<Object> keys) {
    final dates = keys.whereType<DateTime>();
    if (dates.isEmpty) return (x) => x is num ? number(x) : x.toString();
    // Installs the bundled tables synchronously, unless the app already has.
    unawaited(initializeDateFormatting());
    final locale = Intl.verifiedLocale(
      this.locale,
      DateFormat.localeExists,
      onFailure: (_) => 'en',
    );
    final first = dates.first;
    final sameDay = dates.every(
      (d) =>
          d.year == first.year && d.month == first.month && d.day == first.day,
    );
    final year = dates.any((d) => d.year != first.year);
    final time = dates.any(
      (d) => d.hour != 0 || d.minute != 0 || d.second != 0,
    );
    final seconds = dates.any((d) => d.second != 0);
    final day = year ? DateFormat.yMMMd(locale) : DateFormat.MMMd(locale);
    final clock = seconds ? DateFormat.jms(locale) : DateFormat.jm(locale);
    return (x) {
      if (x is! DateTime) return x.toString();
      if (!time) return day.format(x);
      if (sameDay) return clock.format(x);
      return '${day.format(x)} ${clock.format(x)}';
    };
  }
}
