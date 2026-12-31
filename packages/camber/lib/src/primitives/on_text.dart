import 'package:flutter/widgets.dart';

/// Rebuilds when the text changes, and not when only the cursor
/// moves.
class OnText extends StatefulWidget {
  /// Listens to [controller].
  const new({required this.controller, required this.builder, super.key});

  /// Has the text.
  final TextEditingController controller;

  /// Builds with the current text.
  final Widget Function(BuildContext context, String text) builder;

  @override
  State<OnText> createState() => _OnTextState();
}

class _OnTextState extends State<OnText> {
  late String _text = widget.controller.text;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(OnText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_changed);
    widget.controller.addListener(_changed);
    _text = widget.controller.text;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (_text == widget.controller.text) return;
    setState(() => _text = widget.controller.text);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _text);
}
