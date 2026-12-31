// Internal, except for CDetent.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:camber/src/primitives/sheet_motion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

enum _DetentKind { peek, fit, fraction, height }

/// A height a sheet can rest at.
@immutable
class CDetent {
  const new _(this._kind, [this._value = 0]);

  /// A share of the available height. 1 stops just below the status bar.
  const new fraction(double fraction) : this._(_DetentKind.fraction, fraction);

  /// A height in logical pixels.
  const new height(double height) : this._(_DetentKind.height, height);

  /// As high as the content, and never higher than the screen.
  static const CDetent fit = ._(_DetentKind.fit);

  /// Only the header and the actions of a `CSheet`, without its child.
  static const CDetent peek = ._(_DetentKind.peek);

  final _DetentKind _kind;
  final double _value;

  bool get _measures => _kind == .fit || _kind == .peek;

  @override
  bool operator ==(Object other) =>
      other is CDetent && other._kind == _kind && other._value == _value;

  @override
  int get hashCode => Object.hash(_kind, _value);
}

/// Whether any detent measures content height to size the sheet.
bool detentsMeasure(List<CDetent> detents) =>
    detents.any((detent) => detent._measures);

/// Tells nested morphing widgets whether an enclosing sheet already springs its
/// own height when content changes, avoiding dueling height springs.
class SheetMeasureScope extends InheritedWidget {
  const new({required this.measures, required super.child, super.key});

  final bool measures;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SheetMeasureScope>()
          ?.measures ??
      false;

  @override
  bool updateShouldNotify(SheetMeasureScope oldWidget) =>
      measures != oldWidget.measures;
}

/// Places a sheet at the bottom of the screen.
///
/// Between two detents the sheet is laid out at its current height, so what is
/// pinned to its bottom stays visible. Below the smallest one it slides away
/// instead, which needs no layout.
class SheetLayout extends SingleChildRenderObjectWidget {
  const new({
    required this.motion,
    required this.detents,
    required this.topGap,
    required this.keyboard,
    required this.margin,
    required this.maxWidth,
    super.child,
    super.key,
  });

  final SheetMotion motion;
  final List<CDetent> detents;

  /// Always left free above the sheet.
  final double topGap;

  final double keyboard;

  /// The space around a floating sheet.
  final double margin;

  final double maxWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderSheetLayout(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSheetLayout renderObject,
  ) => renderObject.config = this;
}

class RenderSheetLayout extends RenderShiftedBox {
  new(this._config) : super(null);

  SheetLayout _config;
  SheetLayout get config => _config;
  set config(SheetLayout value) {
    final old = _config;
    _config = value;
    if (old.topGap != value.topGap ||
        old.keyboard != value.keyboard ||
        old.margin != value.margin ||
        old.maxWidth != value.maxWidth ||
        !listEquals(old.detents, value.detents)) {
      markNeedsLayout();
    }
  }

  SheetMotion get _motion => _config.motion;

  /// What the detents were last resolved against.
  (Size, double, double, double, double)? _viewport;

  double _keyboard = 0;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion.addListener(_moved);
  }

  @override
  void detach() {
    _motion.removeListener(_moved);
    super.detach();
  }

  void _moved() {
    // Nothing to move before the first layout.
    if (_motion.extents.isEmpty || !(child?.hasSize ?? false)) return;
    if ((_height - child!.size.height).abs() > .01) {
      markNeedsLayout();
    } else {
      _place();
      markNeedsPaint();
      markNeedsSemanticsUpdate();
    }
  }

  double get _height => math.max(0, _motion.layoutExtent - _config.margin);

  void _place() {
    (child!.parentData! as BoxParentData).offset = Offset(
      (size.width - child!.size.width) / 2,
      size.height - _motion.extent - _keyboard * _motion.progress,
    );
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) return;
    final margin = _config.margin;
    final full = math.max<double>(0, size.height - _config.topGap);
    // On a very short screen, the keyboard may cover part of the sheet.
    _keyboard = math.min(_config.keyboard, math.max(0, full - 240));
    final limit = full - _keyboard;
    final width = math.min(_config.maxWidth, size.width - margin * 2);

    double? natural;
    if (_config.detents.any((detent) => detent._measures)) {
      child.layout(
        BoxConstraints(
          minWidth: width,
          maxWidth: width,
          maxHeight: math.max(0, limit - margin),
        ),
        parentUsesSize: true,
      );
      natural = child.size.height;
    }

    var smallest = 0.0;
    final extents = [
      for (final detent in _config.detents)
        smallest = math.min(
          limit,
          math.max(smallest, switch (detent._kind) {
            .fit => natural! + margin,
            .peek => natural! - _motion.bodyHeight + margin,
            .fraction => full * detent._value,
            .height => detent._value,
          }),
        ),
    ];
    final viewport = (size, _keyboard, _config.topGap, margin, width);
    _motion.applyExtents(
      extents,
      jump: _viewport != null && _viewport != viewport,
    );
    _viewport = viewport;

    // A tight layout would stop the content from reporting a new size.
    if (natural == null || (natural - _height).abs() > .01) {
      child.layout(
        BoxConstraints.tightFor(width: width, height: _height),
        parentUsesSize: true,
      );
    }
    _place();
  }
}

/// Marks the part of a sheet that is hidden while it only peeks.
class SheetBody extends SingleChildRenderObjectWidget {
  const new({required this.motion, super.child, super.key});

  final SheetMotion motion;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSheetBody(motion);
}

class _RenderSheetBody extends RenderProxyBox {
  new(this._motion);

  final SheetMotion _motion;

  @override
  void performLayout() {
    super.performLayout();
    _motion.bodyHeight = size.height;
  }

  @override
  void detach() {
    _motion.bodyHeight = 0;
    super.detach();
  }
}
