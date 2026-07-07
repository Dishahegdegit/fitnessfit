import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'app_colors.dart';

/// A theme-aware gradient background container.
class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.darkModeNotifier,
      builder: (context, isDark, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [
                      Color(0xFF1C0E0E), // dark background base
                      Color(0xFF2E1818), // dark surface espresso
                    ]
                  : const [
                      Color(0xFFFAF5EE), // light background base
                      Color(0xFFF0E5D3), // slightly darker warm cream
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: child,
        );
      },
    );
  }
}
