// lib/utils/navigation_utils.dart

import 'package:flutter/material.dart';

class NavigationUtils {
  static void pushWithFadeSlideTransition({
    required BuildContext context,
    required Widget page,
    Duration duration = const Duration(milliseconds: 400),
    Offset beginOffset = const Offset(0.2, 0),
  }) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            ),
          );
        },
        transitionDuration: duration,
      ),
    );
  }
}
