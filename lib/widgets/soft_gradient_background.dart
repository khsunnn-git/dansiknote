import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

class SoftGradientBackground extends StatelessWidget {
  const SoftGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox.expand(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, 0.02),
            radius: isDark ? 1.46 : 1.34,
            colors: isDark
                ? const [
                    AppPalette.darkBackgroundGlow,
                    AppPalette.darkBackground,
                  ]
                : const [AppPalette.white, AppPalette.background],
          ),
        ),
        child: child,
      ),
    );
  }
}
