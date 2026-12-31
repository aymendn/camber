import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Code to read and copy.
class CodeBlock extends StatefulWidget {
  const new(this.source, {this.attached = false, super.key});

  final String source;

  /// Whether it is the last part of a card, instead of a card of its own.
  final bool attached;

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<CodeBlock> {
  Timer? _copied;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.source));
    if (!mounted) return;
    setState(() {
      _copied?.cancel();
      _copied = Timer(
        const Duration(seconds: 2),
        () => setState(() => _copied = null),
      );
    });
  }

  @override
  void dispose() {
    _copied?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final copied = _copied != null;
    final code = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.source,
              textDirection: TextDirection.ltr,
              style: theme.text.xs.copyWith(
                fontFamily: 'Roboto Mono',
                height: 1.6,
                color: theme.colors.foreground,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: CButton.icon(
            (copied ? DemoIcon.check : DemoIcon.copy).widget,
            label: copied ? 'Copied' : 'Copy code',
            size: .sm,
            color: copied ? .success : null,
            onPressed: _copy,
          ),
        ),
      ],
    );
    if (widget.attached) {
      return ColoredBox(color: theme.colors.fill, child: code);
    }
    return CCard(
      variant: .filled,
      clip: true,
      style: const .new(padding: EdgeInsets.zero),
      child: code,
    );
  }
}
