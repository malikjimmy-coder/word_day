import 'package:flutter/services.dart';

class HapticsService {
  /// Light tap feedback (key press)
  static void tap() {
    HapticFeedback.lightImpact();
  }

  /// Success feedback (win, valid word)
  static void success() {
    HapticFeedback.mediumImpact();
  }

  /// Error feedback (invalid word, wrong position)
  static void error() {
    HapticFeedback.heavyImpact();
  }

  /// Warning feedback (hard mode violation)
  static void warning() {
    HapticFeedback.heavyImpact();
  }

  /// Celebration feedback (win)
  static void celebration() {
    HapticFeedback.heavyImpact();
  }
}
