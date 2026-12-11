import 'package:flutter/services.dart';

/// Short physical feedback for a tap, the way the web build uses
/// `navigator.vibrate`.
abstract interface class Haptics {
  /// One bead counted: the 12 ms tick of the web app.
  Future<void> tap();

  /// A free-counting round closed at 33.
  Future<void> freeCycle();

  /// The target is reached.
  Future<void> completion();
}

final class SystemHaptics implements Haptics {
  const SystemHaptics();

  @override
  Future<void> tap() => HapticFeedback.lightImpact();

  @override
  Future<void> freeCycle() => HapticFeedback.mediumImpact();

  @override
  Future<void> completion() async {
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 130));
    await HapticFeedback.heavyImpact();
  }
}

/// Used by widget tests, and by anyone who has switched vibration off.
final class NoHaptics implements Haptics {
  const NoHaptics();

  @override
  Future<void> tap() async {}

  @override
  Future<void> freeCycle() async {}

  @override
  Future<void> completion() async {}
}
