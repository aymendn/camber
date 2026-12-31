import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/primitives/app_bar_header.dart';
import 'package:camber/src/theme/style.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CAppBar].
@immutable
class CAppBarStyle extends CStyle<CAppBarStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.title,
    this.largeTitle,
    this.description,
  });

  /// The fill, made translucent over scrolling content.
  final CColor? background;

  /// The color of the title and icons.
  final CColor? foreground;

  /// The font of the centered title.
  final TextStyle? title;

  /// The font of the open title.
  final TextStyle? largeTitle;

  /// The font of the line below the title.
  final TextStyle? description;

  @override
  CAppBarStyle merge(CAppBarStyle closer) => CAppBarStyle(
    background: closer.background ?? background,
    foreground: closer.foreground ?? foreground,
    title: title?.merge(closer.title) ?? closer.title,
    largeTitle: largeTitle?.merge(closer.largeTitle) ?? closer.largeTitle,
    description: description?.merge(closer.description) ?? closer.description,
  );

  @override
  List<Object?> get props => [
    background,
    foreground,
    title,
    largeTitle,
    description,
  ];
}

/// How large the title of a [CAppBar] starts out.
enum CTitleSize {
  /// Large on the first page of a flow, compact on the pages after it.
  auto,

  /// Starts large and folds into the bar while scrolling.
  large,

  /// Always in the bar.
  compact,
}

/// The title of a page, with room for navigation and actions.
///
/// Most pages don't need to write one: `CScaffold(title: 'Inbox')` makes it.
/// Pass one to `CScaffold.appBar` for more control:
///
/// ```dart
/// CScaffold(
///   appBar: CAppBar(
///     'Inbox',
///     size: .compact,
///     actions: [filter],
///     bottom: search,
///   ),
///   children: messages,
/// );
/// ```
///
/// A back button appears by itself when there is a page to go back to.
class CAppBar extends StatelessWidget {
  /// Creates a bar.
  const new(
    String this.title, {
    this.description,
    this.leading,
    this.onBack,
    this.actions = const [],
    this.actionsSpacing = 0,
    this.size = CTitleSize.auto,
    this.bottom,
    this.cover,
    this.coverHeight = 280,
    this.style,
    super.key,
  }) : child = null,
       _sliver = false;

  /// Creates a bar with any widget as the title, such as a logo.
  const new custom({
    required Widget this.child,
    this.description,
    this.leading,
    this.onBack,
    this.actions = const [],
    this.actionsSpacing = 0,
    this.size = CTitleSize.compact,
    this.bottom,
    this.cover,
    this.coverHeight = 280,
    this.style,
    super.key,
  }) : title = null,
       _sliver = false;

  /// Creates a folding bar for your own [CustomScrollView].
  ///
  /// Inside of a `CScaffold`, use the default constructor instead.
  const new sliver(
    String this.title, {
    this.description,
    this.leading,
    this.onBack,
    this.actions = const [],
    this.actionsSpacing = 0,
    this.cover,
    this.coverHeight = 280,
    this.style,
    super.key,
  }) : child = null,
       bottom = null,
       size = CTitleSize.large,
       _sliver = true;

  /// The title of the page.
  final String? title;

  /// Replaces [title] with any widget.
  final Widget? child;

  /// A short line below the title.
  final String? description;

  /// Replaces the automatic back button. Use [SizedBox.shrink] to hide it.
  final Widget? leading;

  /// Called by the back button instead of closing the page. The button is
  /// there even if there is no page to go back to.
  final VoidCallback? onBack;

  /// Controls at the end of the bar.
  final List<Widget> actions;

  /// The space between [actions].
  final double actionsSpacing;

  /// How large the title starts out.
  final CTitleSize size;

  /// Stays under the title while scrolling, such as a search field or tabs.
  final Widget? bottom;

  /// Fills the open bar behind the title, usually an image. It fades out while
  /// scrolling.
  final Widget? cover;

  /// The height of the open bar when it has a [cover].
  final double coverHeight;

  /// Changes the look of this bar only.
  final CAppBarStyle? style;

  final bool _sliver;

  @override
  Widget build(BuildContext context) {
    // A scaffold draws its own bar, since it knows how far the page scrolled.
    final host = _sliver ? null : AppBarHost.of(context);
    if (host != null) return host.builder(context);
    final header = AppBarHeader.of(
      context,
      this,
      large: _sliver || cover != null || size == CTitleSize.large,
    );
    if (_sliver) return SliverPersistentHeader(pinned: true, delegate: header);
    return header.standalone(context);
  }
}
