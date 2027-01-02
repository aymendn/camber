import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_ai/src/status_switcher.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph, SelectedContent;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:markdown/markdown.dart' as md;

/// Builds a fenced or indented code block inside a [CMarkdown].
///
/// The [language] is the first word after the opening fence, if any.
typedef CCodeBuilder = Widget Function(
  BuildContext context,
  String code,
  String? language,
);

/// The look of a [CMarkdown].
@immutable
class CMarkdownStyle extends CStyle<CMarkdownStyle> {
  /// Creates a partial style.
  const new({this.text, this.link, this.spacing});

  /// The body font. Its color also applies to headings and lists.
  final TextStyle? text;

  /// Links. The accent by default, or the color of the surrounding text when
  /// that is not the theme's own, such as in a colored message bubble.
  final TextStyle? link;

  /// The space between blocks.
  final double? spacing;

  @override
  CMarkdownStyle merge(CMarkdownStyle closer) => CMarkdownStyle(
    text: text?.merge(closer.text) ?? closer.text,
    link: link?.merge(closer.link) ?? closer.link,
    spacing: closer.spacing ?? spacing,
  );

  @override
  List<Object?> get props => [text, link, spacing];
}

/// Shows a model's Markdown reply, including one that is still arriving.
///
/// ```dart
/// CMarkdown(reply.text, onLinkTap: openLink)
/// ```
///
/// While streaming, rebuild it with all the text received so far, not only the
/// new part. What arrives fades in, and what is already there stays still. An
/// unfinished code fence already shows as a code block. Other unfinished syntax
/// shows as typed until it is closed.
///
/// Supported:
///
/// - Paragraphs, hard line breaks, `#` and underlined headings, and rules
/// - Bold, italic, strikethrough and inline code
/// - Nested ordered and unordered lists, and quotes
/// - Fenced and indented code, shown in a [CCodeBlock]
/// - Inline links, reference links and bare web addresses
/// - Tables, which scroll sideways
///
/// Not supported: footnotes, math, syntax highlighting (use [codeBuilder]) and
/// task list checkboxes, which show as typed. Raw HTML is shown as text and
/// never interpreted. Images show only their description. Nothing is ever
/// loaded from the network.
///
/// It needs a bounded width. Text can be selected across blocks. Inside another
/// [SelectableRegion], it joins that selection.
class CMarkdown extends StatefulWidget {
  /// Shows [data].
  const new(
    this.data, {
    this.onLinkTap,
    this.codeBuilder,
    this.selectable = true,
    this.style,
    super.key,
  });

  /// All the Markdown received so far.
  final String data;

  /// Called with the destination of a pressed link. Without it, links can't be
  /// pressed or focused.
  ///
  /// With a keyboard, Tab moves between links and Enter opens one.
  ///
  /// The destination comes from the model and is not checked. Allow only the
  /// schemes you expect, such as `https`, before you open it.
  final ValueChanged<String>? onLinkTap;

  /// Replaces [CCodeBlock], for example to highlight syntax.
  final CCodeBuilder? codeBuilder;

  /// Whether text can be selected.
  final bool selectable;

  /// Changes the look of this text only.
  final CMarkdownStyle? style;

  @override
  State<CMarkdown> createState() => _CMarkdownState();
}

class _CMarkdownState extends State<CMarkdown> {
  // Limits nesting, so hostile input can't exhaust the stack or the width.
  static const _maxDepth = 12;
  static const _inlineTags = {'a', 'br', 'code', 'del', 'em', 'img', 'strong'};

  final _selection = _BlockSelection();

  // Links in one paragraph follow the text, also when it mixes directions.
  final _linkOrder = WidgetOrderTraversalPolicy();
  late List<md.Node> _nodes = _parse(widget.data);

  // Whether the last change only added text, as a reply that is arriving does.
  bool _growing = false;

  static List<md.Node> _parse(String data) => md.Document(
    encodeHtml: false,
    withDefaultBlockSyntaxes: false,
    blockSyntaxes: const [
      md.FencedCodeBlockSyntax(),
      md.TableSyntax(),
      md.EmptyBlockSyntax(),
      md.HtmlBlockSyntax(),
      _SetextSyntax(),
      md.HeaderSyntax(),
      md.CodeBlockSyntax(),
      md.BlockquoteSyntax(),
      md.HorizontalRuleSyntax(),
      md.UnorderedListSyntax(),
      md.OrderedListSyntax(),
      md.LinkReferenceDefinitionSyntax(),
      md.ParagraphSyntax(),
    ],
    extensionSet: md.ExtensionSet(const [], [
      md.InlineHtmlSyntax(),
      md.StrikethroughSyntax(),
      md.AutolinkExtensionSyntax(),
    ]),
  ).parse(data);

  @override
  void didUpdateWidget(CMarkdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data == widget.data) return;
    _nodes = _parse(widget.data);
    _growing = widget.data.startsWith(oldWidget.data);
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final ambient = DefaultTextStyle.of(context).style.color;
    final tinted = ambient != null && ambient != colors.foreground;
    final style = theme.style(
      CMarkdownStyle(
        text: theme.text.base,
        link: TextStyle(
          color: tinted ? ambient : colors.tone(.accent).softForeground,
          decoration: TextDecoration.underline,
        ),
        spacing: 12,
      ),
      widget.style,
    );
    final body = DefaultTextStyle.merge(
      style: style.text,
      child: _blocks(_nodes, style, theme, 0),
    );
    return _Selectable(
      enabled: widget.selectable,
      child: widget.selectable
          ? SelectionContainer(delegate: _selection, child: body)
          : body,
    );
  }

  Widget _blocks(
    List<md.Node> nodes,
    CMarkdownStyle style,
    CThemeValues theme,
    int depth, {
    bool item = false,
  }) {
    final children = <Widget>[];
    var inline = <md.Node>[];
    void flush() {
      if (inline.isEmpty) return;
      children.add(_text(inline, style));
      inline = [];
    }

    for (final node in nodes) {
      if (node is md.Element && !_inlineTags.contains(node.tag)) {
        flush();
        children.add(_block(node, style, theme, depth));
      } else if (item || node is md.Element) {
        // The text of a list item without blank lines has no paragraph.
        inline.add(node);
      } else {
        // Only raw HTML is text outside of a paragraph.
        children.add(Text(node.textContent.trim()));
      }
    }
    flush();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: item ? style.spacing! / 2 : style.spacing!,
      children: [
        for (final child in children)
          // What is nested arrives with the block around it.
          if (depth == 0) _Arrival(animate: _growing, child: child) else child,
      ],
    );
  }

  Widget _text(
    List<md.Node> nodes,
    CMarkdownStyle style, {
    TextStyle? text,
    TextAlign? align,
  }) => FocusTraversalGroup(
    policy: _linkOrder,
    child: _InlineText(
      nodes,
      link: style.link!,
      onLinkTap: widget.onLinkTap,
      growing: _growing,
      style: text,
      align: align,
    ),
  );

  Widget _block(
    md.Element node,
    CMarkdownStyle style,
    CThemeValues theme,
    int depth,
  ) {
    final nodes = node.children ?? const <md.Node>[];
    if (depth >= _maxDepth) return Text(node.textContent.trim());
    switch (node.tag) {
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        final level = int.parse(node.tag[1]);
        final text = theme.text;
        return Semantics(
          header: true,
          headingLevel: level,
          child: _text(
            nodes,
            style,
            text: text.heading(switch (level) {
              1 => text.xl.semibold,
              2 => text.lg.semibold,
              3 => text.base.semibold,
              _ => text.sm.semibold,
            }),
          ),
        );
      case 'hr':
        return const CSeparator();
      case 'pre':
        return _code(node);
      case 'ul' || 'ol':
        return _list(node, style, theme, depth);
      case 'table':
        return _table(node, style, theme);
      case 'blockquote':
        return DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: theme.colors.border, width: 3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Opacity(
              opacity: .75,
              child: _blocks(nodes, style, theme, depth + 1),
            ),
          ),
        );
      default:
        return _text(nodes, style);
    }
  }

  Widget _code(md.Element node) {
    const prefix = 'language-';
    final child = node.children?.firstOrNull;
    final name = child is md.Element ? child.attributes['class'] : null;
    final language = name != null && name.startsWith(prefix)
        ? name.substring(prefix.length)
        : null;
    var code = node.textContent;
    if (code.endsWith('\n')) code = code.substring(0, code.length - 1);
    return widget.codeBuilder?.call(context, code, language) ??
        CCodeBlock(code, language: language, selectable: widget.selectable);
  }

  Widget _list(
    md.Element node,
    CMarkdownStyle style,
    CThemeValues theme,
    int depth,
  ) {
    final ordered = node.tag == 'ol';
    final start = int.tryParse(node.attributes['start'] ?? '') ?? 1;
    final items = (node.children ?? const []).whereType<md.Element>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: style.spacing! / 2,
      children: [
        for (final (index, item) in items.indexed)
          _Arrival(
            animate: _growing && index > 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                SelectionContainer.disabled(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 16),
                    child: Text(
                      ordered ? '${start + index}.' : '•',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _blocks(
                    item.children ?? const [],
                    style,
                    theme,
                    depth + 1,
                    item: true,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _table(md.Element node, CMarkdownStyle style, CThemeValues theme) {
    final rows = [
      for (final section in (node.children ?? const []).whereType<md.Element>())
        for (final row
            in (section.children ?? const []).whereType<md.Element>())
          (row.children ?? const []).whereType<md.Element>().toList(),
    ];
    final columns = rows.fold(0, (n, row) => row.length > n ? row.length : n);
    if (columns == 0) return const SizedBox.shrink();
    final line = BorderSide(color: theme.colors.separator);

    Widget cell(md.Element? cell) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: _text(
          cell?.children ?? const [],
          style,
          text: cell?.tag == 'th' ? theme.text.sm.semibold : theme.text.sm,
          align: switch (cell?.attributes['align']) {
            'center' => TextAlign.center,
            'right' => TextAlign.right,
            'left' => TextAlign.left,
            _ => null,
          },
        ),
      ),
    );

    return _SidewaysScroll(
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder(horizontalInside: line, bottom: line),
        children: [
          for (final row in rows)
            TableRow(
              children: [
                for (var i = 0; i < columns; i++)
                  cell(i < row.length ? row[i] : null),
              ],
            ),
        ],
      ),
    );
  }
}

/// Lets a block in softly if it is new to a reply that is arriving.
class _Arrival extends StatefulWidget {
  const new({required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  State<_Arrival> createState() => _ArrivalState();
}

class _ArrivalState extends State<_Arrival> {
  // Decided once, so more text never plays it again.
  late final bool _animate = widget.animate;

  @override
  Widget build(BuildContext context) => _animate
      ? CReveal(
          visible: true,
          animateOnMount: true,
          keepSpace: true,
          transition: const CTransition(
            opacity: 0,
            offset: Offset(0, .08),
            spring: .press,
          ),
          child: widget.child,
        )
      : widget.child;
}

/// Waits for a second character, so the start of a list that is still arriving
/// does not turn the line above into a heading for a moment.
class _SetextSyntax extends md.SetextHeaderSyntax {
  const new();

  @override
  bool canParse(md.BlockParser parser) =>
      parser.current.content.trim().length > 1 && super.canParse(parser);
}

/// One paragraph, heading or cell.
class _InlineText extends StatefulWidget {
  const new(
    this.nodes, {
    required this.link,
    required this.onLinkTap,
    required this.growing,
    this.style,
    this.align,
  });

  final List<md.Node> nodes;
  final TextStyle link;
  final ValueChanged<String>? onLinkTap;

  /// Whether the last change only added to the reply.
  final bool growing;
  final TextStyle? style;
  final TextAlign? align;

  @override
  State<_InlineText> createState() => _InlineTextState();
}

class _InlineTextState extends State<_InlineText>
    with SingleTickerProviderStateMixin {
  // Kept between builds, so a press or the focus survives text arriving in the
  // middle.
  final _links = <_Link>[];
  int _count = 0;

  // The length of the text so far, while building.
  int _length = 0;

  // The text of the last build, and where later additions to it start. Each
  // fades in from the time it arrived.
  String? _shown;
  final _added = <({int start, Duration time})>[];
  Duration _time = Duration.zero;
  late final Ticker _ticker = createTicker(
    (elapsed) => setState(() => _time = elapsed),
  );

  @override
  void deactivate() {
    super.deactivate();
    // Parks the focus until this is moved or disposed, as [Focus] does.
    for (final link in _links) {
      link.attachment.reparent();
    }
  }

  @override
  void dispose() {
    for (final link in _links) {
      link.dispose();
    }
    _ticker.dispose();
    super.dispose();
  }

  /// Fades in what was added to the end since the last build.
  TextSpan _fade(TextSpan text) {
    final still =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        // Folded away, where time stands still.
        !TickerMode.valuesOf(context).enabled;
    final ms = still ? 0 : CSpring.move.resolve(CTheme.of(context).motion).ms;
    final now = text.toPlainText();
    final before = _shown;
    _shown = now;
    if (before != now) {
      if (before == null || !widget.growing) {
        _added.clear();
      } else if (now.startsWith(before)) {
        _added.add((start: before.length, time: _time));
      } else {
        // Closing a mark such as ** rewrites the end. What is before it goes
        // on fading.
        var same = 0;
        while (same < now.length &&
            same < before.length &&
            now[same] == before[same]) {
          same++;
        }
        _added.removeWhere((part) => part.start > same);
      }
    }
    double shown(Duration time) =>
        ms == 0 ? 1 : ((_time - time).inMilliseconds / ms).clamp(0, 1);
    _added.removeWhere((part) => shown(part.time) == 1);
    if (_added.isEmpty) {
      _ticker.stop();
      _time = Duration.zero;
      return text;
    }
    if (!_ticker.isActive) _ticker.start();

    final color =
        widget.style?.color ??
        DefaultTextStyle.of(context).style.color ??
        context.colors.foreground;
    var offset = 0;
    TextSpan fade(TextSpan span) {
      final text = span.text;
      if (text == null) {
        return TextSpan(
          children: [
            for (final child in span.children!) fade(child as TextSpan),
          ],
        );
      }
      final start = offset;
      offset += text.length;
      final style = span.style!;
      var from = 0;
      final parts = <TextSpan>[];
      void add(int to, double opacity) {
        if (to <= from) return;
        Color? faded(Color? color) => color?.withValues(
          alpha: color.a * Curves.easeOut.transform(opacity),
        );
        parts.add(
          TextSpan(
            text: text.substring(from, to),
            recognizer: span.recognizer,
            style: style.copyWith(
              color: faded(style.color ?? color),
              backgroundColor: faded(style.backgroundColor),
              decorationColor: faded(style.decorationColor),
            ),
          ),
        );
        from = to;
      }

      var opacity = 1.0;
      for (final part in _added) {
        add((part.start - start).clamp(0, text.length), opacity);
        opacity = shown(part.time);
      }
      add(text.length, opacity);
      return TextSpan(children: parts);
    }

    return fade(text);
  }

  _Link? _link(String? href) {
    final onLinkTap = widget.onLinkTap;
    if (onLinkTap == null || href == null) return null;
    if (_count == _links.length) {
      late final _Link link;
      link = _Link(context, () => _paragraph, () => _onFocusChange(link));
      _links.add(link);
    }
    return _links[_count++]
      ..range = null
      ..tap.onTap = () => onLinkTap(href);
  }

  /// The text itself, below what makes it selectable.
  RenderParagraph? get _paragraph {
    RenderParagraph? found;
    void visit(RenderObject object) {
      if (found != null) return;
      if (object is RenderParagraph) {
        found = object;
      } else {
        object.visitChildren(visit);
      }
    }

    if (mounted) context.findRenderObject()?.visitChildren(visit);
    return found;
  }

  void _onFocusChange(_Link link) {
    if (!mounted) return;
    setState(() {});
    if (!link.focus.hasFocus) return;
    // Traversal only reveals the paragraph, which can be taller than the view.
    final paragraph = _paragraph;
    final box = link.boxes(paragraph).firstOrNull;
    if (box != null) paragraph!.showOnScreen(rect: box.inflate(4));
  }

  // A recognizer only covers the text of its own span, so it goes down to the
  // leaves.
  InlineSpan _span(md.Node node, TextStyle style, _Link? link, int depth) {
    TextSpan leaf(String text, [TextStyle? own]) {
      final start = _length;
      _length += text.length;
      // A link without visible text would be an invisible focus stop.
      if (link != null && text.trim().isNotEmpty) {
        link.range = TextRange(start: link.range?.start ?? start, end: _length);
      }
      return TextSpan(text: text, style: own ?? style, recognizer: link?.tap);
    }

    if (node is! md.Element || depth >= _CMarkdownState._maxDepth) {
      return leaf(node.textContent.replaceAll('\n', ' '));
    }
    TextSpan nested(TextStyle style, [_Link? own]) => TextSpan(
      children: [
        for (final child in node.children ?? const <md.Node>[])
          _span(child, style, own ?? link, depth + 1),
      ],
    );

    return switch (node.tag) {
      'strong' => nested(style.copyWith(fontWeight: FontWeight.w600)),
      'em' => nested(style.copyWith(fontStyle: FontStyle.italic)),
      'del' => nested(
        style.copyWith(
          decoration: TextDecoration.combine([
            style.decoration ?? TextDecoration.none,
            TextDecoration.lineThrough,
          ]),
        ),
      ),
      'a' => nested(style.merge(widget.link), _link(node.attributes['href'])),
      'br' => leaf('\n'),
      'img' => leaf(
        _description(node),
        style.copyWith(fontStyle: FontStyle.italic),
      ),
      'code' => leaf(
        node.textContent,
        style.copyWith(
          fontFamily: context.text.code.fontFamily,
          fontFamilyFallback: context.text.code.fontFamilyFallback,
          backgroundColor: DefaultTextStyle.of(context).style.color
              ?.withValues(alpha: .08),
        ),
      ),
      _ => nested(style),
    };
  }

  // The parser always escapes this attribute for HTML.
  static String _description(md.Element image) {
    final alt = (image.attributes['alt'] ?? '')
        .replaceAll('&quot;', '"')
        .replaceAll('&#x27;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
    return alt.isEmpty ? image.attributes['src'] ?? '' : alt;
  }

  @override
  Widget build(BuildContext context) {
    _count = 0;
    _length = 0;
    final text = TextSpan(
      children: [
        for (final node in widget.nodes)
          _span(node, const TextStyle(), null, 0),
      ],
    );
    _Link? focused;
    for (final (index, link) in _links.indexed) {
      if (index >= _count) link.range = null;
      link.attachment.reparent();
      link.focus.canRequestFocus = link.range != null;
      if (link.focus.hasFocus) focused = link;
    }
    return CustomPaint(
      foregroundPainter: focused == null
          ? null
          : _LinkFocusPainter(focused, () => _paragraph, context.colors.focus),
      child: Text.rich(
        _fade(text),
        style: widget.style,
        textAlign: widget.align,
      ),
    );
  }
}

/// A link that can be pressed, and focused without a widget of its own.
class _Link {
  new(
    BuildContext context,
    RenderParagraph? Function() paragraph,
    VoidCallback onFocusChange,
  ) {
    focus = _LinkFocusNode(() {
      final text = paragraph();
      final box = boxes(text).firstOrNull;
      return box == null
          ? null
          : MatrixUtils.transformRect(text!.getTransformTo(null), box);
    })..addListener(onFocusChange);
    attachment = focus.attach(context, onKeyEvent: _onKey);
  }

  final tap = TapGestureRecognizer();
  late final FocusNode focus;
  late final FocusAttachment attachment;

  /// The text it covers, or null if there is nothing to see.
  TextRange? range;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.enter &&
        event.logicalKey != LogicalKeyboardKey.numpadEnter) {
      return KeyEventResult.ignored;
    }
    // Holding the key opens the link once.
    if (event is KeyDownEvent) tap.onTap?.call();
    return KeyEventResult.handled;
  }

  /// One box for each line of the link, in the space of [paragraph].
  List<Rect> boxes(RenderParagraph? paragraph) {
    final range = this.range;
    if (range == null || paragraph == null || !paragraph.hasSize) return [];
    final lines = <Rect>[];
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(baseOffset: range.start, extentOffset: range.end),
    )) {
      final rect = box.toRect();
      final last = lines.lastOrNull;
      // Spans with their own style have their own boxes.
      if (last != null &&
          rect.center.dy > last.top &&
          rect.center.dy < last.bottom &&
          rect.left <= last.right + 1 &&
          rect.right >= last.left - 1) {
        lines.last = last.expandToInclude(rect);
      } else {
        lines.add(rect);
      }
    }
    return lines;
  }

  void dispose() {
    tap.dispose();
    focus.dispose();
  }
}

/// Reports where the link starts, rather than the whole paragraph.
class _LinkFocusNode extends FocusNode {
  new(this._rect);

  final Rect? Function() _rect;

  @override
  Rect get rect => _rect() ?? super.rect;
}

/// The focus ring, around each line of a link.
class _LinkFocusPainter extends CustomPainter {
  new(this.link, this.paragraph, this.color) : range = link.range;

  final _Link link;
  final TextRange? range;
  final RenderParagraph? Function() paragraph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final box in link.boxes(paragraph())) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box.inflate(1), const Radius.circular(3)),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_LinkFocusPainter oldDelegate) =>
      oldDelegate.link != link ||
      oldDelegate.range != range ||
      oldDelegate.color != color;
}

/// The look of a [CCodeBlock].
@immutable
class CCodeBlockStyle extends CStyle<CCodeBlockStyle> {
  /// Creates a partial style.
  const new({this.container, this.header, this.code, this.padding});

  /// The box around everything.
  final CPartStyle? container;

  /// The name of the language.
  final TextStyle? header;

  /// The code.
  final TextStyle? code;

  /// The space around the code.
  final EdgeInsetsGeometry? padding;

  @override
  CCodeBlockStyle merge(CCodeBlockStyle closer) => CCodeBlockStyle(
    container: CPartStyle.merge(container, closer.container),
    header: header?.merge(closer.header) ?? closer.header,
    code: code?.merge(closer.code) ?? closer.code,
    padding: closer.padding ?? padding,
  );

  @override
  List<Object?> get props => [container, header, code, padding];
}

/// Code with the name of its language and a button that copies it.
///
/// ```dart
/// CCodeBlock('flutter pub add camber_ai', language: 'bash')
/// ```
///
/// Long lines scroll sideways. The code is shown in one color and always reads
/// from left to right. It needs a bounded width.
class CCodeBlock extends StatefulWidget {
  /// Shows [code].
  const new(
    this.code, {
    this.language,
    this.copyLabel = 'Copy code',
    this.copiedLabel = 'Copied',
    this.copyFailedLabel = "Couldn't copy",
    this.onCopied,
    this.selectable = true,
    this.style,
    super.key,
  });

  /// The code, copied exactly as given.
  final String code;

  /// Shown in the header, such as `dart`.
  final String? language;

  /// Read by screen readers for the copy button.
  final String copyLabel;

  /// Read by screen readers after copying.
  final String copiedLabel;

  /// Read by screen readers if the clipboard is not available.
  final String copyFailedLabel;

  /// Called after the code is on the clipboard.
  final VoidCallback? onCopied;

  /// Whether the code can be selected.
  final bool selectable;

  /// Changes the look of this block only.
  final CCodeBlockStyle? style;

  @override
  State<CCodeBlock> createState() => _CCodeBlockState();
}

enum _Copy { idle, copied, failed }

class _CCodeBlockState extends State<CCodeBlock> {
  _Copy _copy = _Copy.idle;
  Timer? _reset;

  @override
  void didUpdateWidget(CCodeBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    // What was copied is no longer what is shown.
    if (oldWidget.code != widget.code) {
      _reset?.cancel();
      _copy = _Copy.idle;
    }
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _onCopy() async {
    final code = widget.code;
    var result = _Copy.copied;
    try {
      await Clipboard.setData(ClipboardData(text: code));
    } on PlatformException {
      // Browsers can refuse access.
      result = _Copy.failed;
    }
    if (!mounted) return;
    if (result == _Copy.copied) widget.onCopied?.call();
    if (!mounted || code != widget.code) return;
    _reset?.cancel();
    setState(() => _copy = result);
    _reset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copy = _Copy.idle);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.style(
      CCodeBlockStyle(
        container: CPartStyle(
          background: .from(colors.surfaceSecondary),
          border: const .new(.border),
          radius: .md,
        ),
        header: theme.text.xs.medium.copyWith(color: colors.muted),
        code: theme.text.code,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      ),
      widget.style,
    );
    return _Selectable(
      enabled: widget.selectable,
      child: CSurface(
        style: style.container!,
        clip: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SelectionContainer.disabled(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.language ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style.header,
                      ),
                    ),
                    MergeSemantics(
                      child: Semantics(
                        liveRegion: _copy != _Copy.idle,
                        child: CButton.icon(
                          StatusSwitcher(
                            child: _CopyIcon(_copy, key: ValueKey(_copy)),
                          ),
                          label: switch (_copy) {
                            _Copy.idle => widget.copyLabel,
                            _Copy.copied => widget.copiedLabel,
                            _Copy.failed => widget.copyFailedLabel,
                          },
                          size: CSize.sm,
                          loading: false,
                          haptic: CHaptic.light,
                          onPressed: _onCopy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: _SidewaysScroll(
                padding: style.padding,
                child: Text(widget.code, softWrap: false, style: style.code),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two sheets, a check or a cross.
class _CopyIcon extends StatelessWidget {
  const new(this.state, {super.key});

  final _Copy state;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final color = switch (state) {
      _Copy.idle => theme.colors.muted,
      _Copy.copied => theme.colors.tone(.success).softForeground,
      _Copy.failed => theme.colors.tone(.danger).softForeground,
    };
    final own = switch (state) {
      _Copy.idle => null,
      _Copy.copied => theme.icons.check,
      _Copy.failed => theme.icons.close,
    };
    return own != null
        ? Icon(own, color: color)
        : CustomPaint(
            size: Size.square(IconTheme.of(context).size ?? 18),
            painter: _CopyPainter(state, color),
          );
  }
}

class _CopyPainter extends CustomPainter {
  const new(this.state, this.color);

  final _Copy state;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.scale(size.width / 24, size.height / 24);
    switch (state) {
      case _Copy.idle:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(9, 9, 20, 20, const Radius.circular(3)),
            stroke,
          )
          ..drawPath(
            Path()
              ..moveTo(5.5, 15)
              ..quadraticBezierTo(4, 15, 4, 13)
              ..lineTo(4, 7)
              ..quadraticBezierTo(4, 4, 7, 4)
              ..lineTo(13, 4)
              ..quadraticBezierTo(15, 4, 15, 5.5),
            stroke,
          );
      case _Copy.copied:
        canvas.drawPath(
          Path()
            ..moveTo(5.5, 12.5)
            ..lineTo(10, 17)
            ..lineTo(18.5, 7.5),
          stroke,
        );
      case _Copy.failed:
        canvas
          ..drawLine(const Offset(7, 7), const Offset(17, 17), stroke)
          ..drawLine(const Offset(17, 7), const Offset(7, 17), stroke);
    }
  }

  @override
  bool shouldRepaint(_CopyPainter oldDelegate) =>
      oldDelegate.state != state || oldDelegate.color != color;
}

/// Scrolls wide content, with a bar for people who only have a mouse wheel.
class _SidewaysScroll extends StatefulWidget {
  const new({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  State<_SidewaysScroll> createState() => _SidewaysScrollState();
}

class _SidewaysScrollState extends State<_SidewaysScroll> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawScrollbar(
    controller: _scroll,
    thumbColor: context.colors.muted.withValues(alpha: .4),
    thickness: 4,
    radius: const Radius.circular(2),
    crossAxisMargin: 3,
    mainAxisMargin: 12,
    child: ScrollConfiguration(
      // The bar above is enough.
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: widget.padding,
        child: widget.child,
      ),
    ),
  );
}

/// Puts each block on its own line when copied.
class _BlockSelection extends StaticSelectionContainerDelegate {
  @override
  SelectedContent? getSelectedContent() {
    final parts = [
      for (final selectable in selectables)
        if (selectable.getSelectedContent()?.plainText case final text?
            when text.isNotEmpty)
          text,
    ];
    return parts.isEmpty ? null : SelectedContent(plainText: parts.join('\n'));
  }
}

/// Makes text selectable, unless something around it already does.
class _Selectable extends StatelessWidget {
  const new({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return SelectionContainer.disabled(child: child);
    if (SelectionContainer.maybeOf(context) != null) return child;
    return SelectableRegion(
      selectionControls: _touch ? _handles : emptyTextSelectionControls,
      contextMenuBuilder: (context, state) => _SelectionMenu(state),
      child: child,
    );
  }
}

final _handles = _SelectionHandles();

bool get _touch => switch (defaultTargetPlatform) {
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => true,
  _ => false,
};

/// Round handles in the accent color, like those of Camber's text fields.
class _SelectionHandles extends TextSelectionControls
    with TextSelectionHandleControls {
  static const _dot = 12.0;

  @override
  Size getHandleSize(double textLineHeight) =>
      Size(_dot, textLineHeight + _dot);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      Offset(_dot / 2, type == TextSelectionHandleType.left ? _dot : 0);

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final color = context.colors.accent;
    final dot = Container(
      width: _dot,
      height: _dot,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    final stem = Container(width: 2, height: textLineHeight, color: color);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: type == TextSelectionHandleType.left
            ? [dot, stem]
            : [stem, dot],
      ),
    );
  }
}

class _SelectionMenu extends StatelessWidget {
  const new(this.state);

  final SelectableRegionState state;

  @override
  Widget build(BuildContext context) {
    final items = state.contextMenuButtonItems;
    if (items.isEmpty) return const SizedBox.shrink();
    final anchors = state.contextMenuAnchors;
    final top = MediaQuery.paddingOf(context).top + 8;
    final offset = Offset(8, top);
    final above = anchors.primaryAnchor - offset;
    return Padding(
      padding: EdgeInsets.fromLTRB(8, top, 8, 8),
      child: CustomSingleChildLayout(
        delegate: _touch
            ? TextSelectionToolbarLayoutDelegate(
                anchorAbove: above - const Offset(0, 8),
                anchorBelow:
                    (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
                    offset +
                    const Offset(0, 20),
              )
            : DesktopTextSelectionToolbarLayoutDelegate(anchor: above),
        child: CSurface(
          style: const .new(
            background: .overlay,
            shadow: .overlay,
            radius: .md,
            padding: .all(4),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in items)
                  CButton(
                    _label(context, item),
                    size: CSize.sm,
                    variant: CVariant.ghost,
                    style: const .new(radius: .sm),
                    onPressed: item.onPressed,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _label(BuildContext context, ContextMenuButtonItem item) {
    final words = WidgetsLocalizations.of(context);
    return item.label ??
        switch (item.type) {
          ContextMenuButtonType.copy => words.copyButtonLabel,
          ContextMenuButtonType.selectAll => words.selectAllButtonLabel,
          ContextMenuButtonType.lookUp => words.lookUpButtonLabel,
          ContextMenuButtonType.searchWeb => words.searchWebButtonLabel,
          ContextMenuButtonType.share => words.shareButtonLabel,
          _ => item.type.name,
        };
  }
}
