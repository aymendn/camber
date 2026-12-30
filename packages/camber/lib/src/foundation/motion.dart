import 'package:flutter/physics.dart';

/// The springs behind Camber's motion.
abstract final class CSprings {
  /// Quick, with no visible overshoot. For presses and toggles.
  static final SpringDescription snappy =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 250),
      );

  /// Calm, with no overshoot. For sheets and other large surfaces.
  static final SpringDescription smooth =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 420),
      );

  /// A small overshoot. For playful, larger movement.
  static final SpringDescription bouncy =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 450),
        bounce: 0.2,
      );
}
