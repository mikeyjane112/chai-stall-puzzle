import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Responsive helpers — one place for every size decision.
///
/// Portrait-first. Breakpoints are on the *short* side (width in
/// portrait), so the same code works on a 360px phone, a 430px
/// phone and a 800px tablet without a separate layout per device.
///
/// Performance note: these are pure functions of [BoxConstraints] /
/// [MediaQueryData] — they cost nothing per frame and are never
/// called from the Flame game loop.
class Responsive {
  const Responsive._();

  /// Small phone: width < 400 logical px (e.g. 360x740).
  static bool isSmall(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 400;

  /// Tablet / large: width >= 600 logical px.
  static bool isLarge(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600;

  /// The square the 8x8 board may occupy: the full width minus
  /// side padding, capped so it never crowds the tray on tall
  /// screens, and never taller than 58% of the height.
  static double boardSize(BoxConstraints c) {
    final byWidth = c.maxWidth - 32;
    final byHeight = c.maxHeight * 0.58;
    return math.min(byWidth, byHeight).clamp(280.0, 560.0);
  }

  /// Minimum touch target (Material: 48px). Tray pieces and
  /// buttons never go below this, even on a 360px phone.
  static const double minTouch = 48.0;

  /// Body text size that scales a little with width, then stops
  /// — text must not keep growing on a tablet.
  static double bodyText(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return (14 + (w - 360) / 120).clamp(14.0, 18.0);
  }
}
