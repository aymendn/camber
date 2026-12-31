import 'dart:async';

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/form_scope.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Checks a group of fields together, and submits them once they are valid.
///
/// ```dart
/// CForm(
///   onSubmit: () => api.signUp(email),
///   child: Column(
///     spacing: 16,
///     children: [
///       CTextField(
///         label: 'Email',
///         validator: CValidators.all([
///           CValidators.required(),
///           CValidators.email(),
///         ]),
///         onChanged: (value) => email = value,
///       ),
///       const CButton.submit('Create account'),
///     ],
///   ),
/// )
/// ```
///
/// Fields say what is wrong after the first try, and then keep up while the
/// user types. The first one with a problem gets the focus. `CButton.submit`
/// shows progress until [onSubmit] is done. Show problems from your server with
/// the `error` of a field.
///
/// It is a Flutter [Form] inside, so other form fields work in it too.
class CForm extends StatefulWidget {
  /// Creates a form.
  const new({
    required this.onSubmit,
    required this.child,
    this.controller,
    super.key,
  });

  /// Called when the user submits and every field is valid.
  final FutureOr<void> Function() onSubmit;

  /// The fields, in any layout.
  final Widget child;

  /// Submits or resets the form from elsewhere.
  final CFormController? controller;

  @override
  State<CForm> createState() => _CFormState();
}

/// Controls a [CForm] from outside of it.
class CFormController {
  _CFormState? _form;

  _CFormState get _attached =>
      _form ?? (throw FlutterError('This CFormController has no CForm.'));

  /// Shows what is wrong, and returns whether everything is valid.
  bool validate() => _attached._validate();

  /// The same as pressing `CButton.submit`.
  Future<void> submit() => _attached._submit();

  /// Hides what is wrong until the next try, and puts back the initial text.
  void reset() => _attached._key.currentState!.reset();

  /// Whether a submit is still running.
  bool get isSubmitting => _form?._submitting ?? false;
}

class _CFormState extends State<CForm> {
  final _key = GlobalKey<FormState>();
  Future<void>? _running;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    widget.controller?._form = this;
  }

  @override
  void didUpdateWidget(CForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._form = null;
      widget.controller?._form = this;
    }
  }

  @override
  void dispose() {
    if (widget.controller?._form == this) widget.controller?._form = null;
    super.dispose();
  }

  bool _validate() {
    // Fields may still have something typed to hand over.
    for (final commit in [..._drafts]) {
      commit();
    }
    final wrong = _key.currentState!.validateGranularly().toList();
    if (wrong.isEmpty) return true;
    double top(FormFieldState<Object?> field) {
      final box = field.context.findRenderObject();
      return box is RenderBox && box.hasSize
          ? box.localToGlobal(Offset.zero).dy
          : double.infinity;
    }

    wrong.sort((a, b) => top(a).compareTo(top(b)));
    final first = wrong.first.context;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final ms = reduced ? 0 : CSpring.move.resolve(motionOf(context)).ms;
    Scrollable.ensureVisible(
      first,
      alignment: .3,
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOutCubic,
    );
    _firstFocus(first)?.requestFocus();
    return false;
  }

  /// The first thing in [field] that takes the keyboard.
  static FocusNode? _firstFocus(BuildContext field) {
    bool inside(FocusNode node) {
      var found = false;
      node.context?.visitAncestorElements((element) {
        found = element == field;
        return !found;
      });
      return found;
    }

    return FocusScope.of(field).traversalDescendants
        .where((node) => node.canRequestFocus && inside(node))
        .firstOrNull;
  }

  /// What fields do before the form looks at them.
  final Set<VoidCallback> _drafts = {};

  /// Submits once, however many keys and buttons ask for it meanwhile.
  Future<void> _submit() =>
      _running ??= _run().whenComplete(() => _running = null);

  Future<void> _run() async {
    if (!_validate()) return;
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorStateOfType<_CFormState>() == this) {
      focus?.unfocus();
    }
    final result = widget.onSubmit();
    if (result is! Future<void>) return;
    if (mounted) setState(() => _submitting = true);
    try {
      await result;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => FormScope(
    submit: _submit,
    submitting: _submitting,
    child: Form(key: _key, child: widget.child),
  );
}

/// Adds your own kind of input to a [CForm].
///
/// ```dart
/// CFormField(
///   value: rating,
///   validator: CValidators.required('Pick a rating'),
///   builder: (context, error) => StarRating(rating, error: error),
/// )
/// ```
///
/// Every Camber input does this already when it has a `validator`.
class CFormField<T extends Object> extends FormField<T> {
  /// Creates a field.
  new({
    required this.value,
    required Widget Function(BuildContext context, String? error) builder,
    super.validator,
    super.onReset,
    super.key,
  }) : super(
         initialValue: value,
         builder: (state) =>
             builder(state.context, (state as _CFormFieldState<T>)._error),
       );

  /// The current value. It stays with you, like everywhere in Camber.
  final T? value;

  @override
  FormFieldState<T> createState() => _CFormFieldState<T>();
}

class _CFormFieldState<T extends Object> extends FormFieldState<T> {
  bool _tried = false;

  // Worked out while building, so it goes away as soon as the value is right.
  String? get _error => _tried ? widget.validator?.call(value) : null;

  @override
  String? get errorText => _error;

  @override
  bool get hasError => _error != null;

  @override
  void didUpdateWidget(CFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = (widget as CFormField<T>).value;
    if (next != value) setValue(next);
  }

  @override
  bool validate() {
    _tried = true;
    return super.validate();
  }

  @override
  void reset() {
    _tried = false;
    super.reset();
    setValue((widget as CFormField<T>).value);
  }
}

/// Checks for the `validator` of a field.
///
/// Each returns null when all is well and a message otherwise. Combine them
/// with [all].
abstract final class CValidators {
  /// Something has to be filled in or chosen.
  static FormFieldValidator<T> required<T extends Object>([
    String message = 'Required',
  ]) => (value) {
    final empty = switch (value) {
      null || false => true,
      final String text => text.trim().isEmpty,
      final Iterable<Object?> items => items.isEmpty,
      _ => false,
    };
    return empty ? message : null;
  };

  /// Needs an email address, if there is any text.
  static FormFieldValidator<String> email([
    String message = 'Enter a valid email',
  ]) => pattern(RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s.]+$'), message);

  /// Needs at least [length] characters, if there is any text. Put it after
  /// [required] when there has to be some.
  static FormFieldValidator<String> minLength(int length, [String? message]) =>
      (value) {
        final count = (value ?? '').characters.length;
        return count > 0 && count < length
            ? message ?? 'Use at least $length characters'
            : null;
      };

  /// Allows no more than [length] characters.
  static FormFieldValidator<String> maxLength(int length, [String? message]) =>
      (value) => (value ?? '').characters.length > length
      ? message ?? 'Use at most $length characters'
      : null;

  /// Needs a number of [least] or more, if there is any.
  static FormFieldValidator<num> min(num least, [String? message]) =>
      (value) => value != null && value < least
      ? message ?? 'Use $least or more'
      : null;

  /// Needs a number of [most] or less, if there is any.
  static FormFieldValidator<num> max(num most, [String? message]) =>
      (value) =>
          value != null && value > most ? message ?? 'Use $most or less' : null;

  /// Needs the same value as [other] returns, such as a repeated password.
  static FormFieldValidator<T> match<T extends Object>(
    T? Function() other, [
    String message = 'These do not match',
  ]) =>
      (value) => value == other() ? null : message;

  /// Needs text that matches [pattern], if there is any.
  static FormFieldValidator<String> pattern(RegExp pattern, String message) =>
      (value) {
        final text = (value ?? '').trim();
        return text.isEmpty || pattern.hasMatch(text) ? null : message;
      };

  /// The first problem that any of the [validators] finds.
  static FormFieldValidator<T> all<T extends Object>(
    List<FormFieldValidator<T>> validators,
  ) => (value) {
    for (final validator in validators) {
      final problem = validator(value);
      if (problem != null) return problem;
    }
    return null;
  };
}

/// Internal. [builder], with the error of [validator] if there is one.
Widget validated<T extends Object>({
  required T? value,
  required FormFieldValidator<T>? validator,
  required String? error,
  required Widget Function(BuildContext context, String? error) builder,
  VoidCallback? onReset,
  Key? fieldKey,
}) => CFormField<T>(
  key: fieldKey,
  value: value,
  validator: validator,
  onReset: onReset,
  builder: (context, problem) => builder(context, error ?? problem),
);

/// Internal. Lets the form around [context] ask for what was typed but not
/// handed over yet. Returns what stops that.
VoidCallback beforeSubmit(BuildContext context, VoidCallback commit) {
  final form = context.findAncestorStateOfType<_CFormState>();
  form?._drafts.add(commit);
  return () => form?._drafts.remove(commit);
}
