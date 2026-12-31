// Written for copying into other apps, whose Dart may be older.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef OnboardingStep = ({String title, String description, Widget visual});

/// Walks through a short sequence of steps before entering an app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    required this.steps,
    required this.onFinished,
    this.onSkip,
    super.key,
  });

  final List<OnboardingStep> steps;
  final VoidCallback onFinished;
  final VoidCallback? onSkip;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  bool get _last => _step == widget.steps.length - 1;

  void _next() {
    if (_last) {
      widget.onFinished();
    } else {
      setState(() => _step++);
    }
  }

  @override
  Widget build(BuildContext context) => CScaffold(
    style: const CScaffoldStyle(maxWidth: 440),
    appBar: CAppBar(
      '',
      size: .compact,
      actions: [
        if (!_last && widget.onSkip != null)
          CButton('Skip', variant: .ghost, size: .sm, onPressed: widget.onSkip),
      ],
    ),
    align: MainAxisAlignment.center,
    footer: Row(
      spacing: 12,
      children: [
        if (_step > 0)
          CButton(
            'Back',
            variant: .soft,
            onPressed: () => setState(() => _step--),
          ),
        Expanded(
          child: CButton(
            _last ? 'Get started' : 'Continue',
            expand: true,
            onPressed: _next,
          ),
        ),
      ],
    ),
    children: [
      CStepFlow(
        step: _step,
        children: [
          for (final step in widget.steps)
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                step.visual,
                Text(
                  step.title,
                  textAlign: TextAlign.center,
                  style: context.text.xxl.semibold,
                ),
                Text(
                  step.description,
                  textAlign: TextAlign.center,
                  style: context.text.base.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ],
            ),
        ],
      ),
      Center(
        child: CStepper.dots(
          step: _step,
          count: widget.steps.length,
          onChanged: (value) => setState(() => _step = value),
        ),
      ),
    ],
  );
}
