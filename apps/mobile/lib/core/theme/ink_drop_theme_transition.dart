import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme_provider.dart';

/// Native Material Theme Transition Controller
/// Smoothly cross-fades theme colors across all active surfaces using Flutter's
/// built-in Material theme animation duration with a crisp tactile haptic pulse.
class InkDropThemeTransition {
  static final GlobalKey rootRepaintBoundaryKey = GlobalKey();

  /// Trigger the native smooth theme transition with light tactile haptic feedback
  static Future<void> trigger(
    BuildContext context,
    WidgetRef ref, {
    Offset? origin,
  }) async {
    HapticFeedback.lightImpact();
    ref.read(themeModeProvider.notifier).toggleTheme();
  }
}
