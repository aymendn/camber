import 'package:flutter/physics.dart';

/// The springs behind Camber's motion.
abstract final class CamberSprings {
  /// Quick, with no visible overshoot. For presses and toggles.
  static final SpringDescription snappy =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 250),
      );

  /// A small overshoot. For sheets, dialogs and larger movement.
  static final SpringDescription bouncy =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 450),
        bounce: 0.2,
      );
}
