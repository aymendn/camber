import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Where Camber sends feedback to the system.
enum CHaptics {
  /// Android and iOS apps only.
  auto,

  /// Request feedback on every platform.
  on,

  /// Never request feedback.
  off;

  /// Requests one pulse if the platform and theme allow it.
  void play(CHaptic feedback) {
    if (this == off || feedback == CHaptic.none) return;
    if (this == auto &&
        (kIsWeb ||
            !const {
              TargetPlatform.android,
              TargetPlatform.iOS,
            }.contains(defaultTargetPlatform))) {
      return;
    }
    unawaited(switch (feedback) {
      CHaptic.selection => HapticFeedback.selectionClick(),
      CHaptic.light => HapticFeedback.lightImpact(),
      CHaptic.medium => HapticFeedback.mediumImpact(),
      CHaptic.none => Future<void>.value(),
    });
  }
}

/// The feedback for one action.
enum CHaptic {
  /// No pulse.
  none,

  /// Changing a selection.
  selection,

  /// Activating an action.
  light,

  /// A destructive action or a long press.
  medium,
}
