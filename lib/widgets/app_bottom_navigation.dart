import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _spacing = 32.0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        color: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              label: '홈',
              selected: currentIndex == 0,
              onTap: () => onTap(0),
            ),
            const SizedBox(width: _spacing),
            _NavItem(
              icon: Icons.insights_outlined,
              label: '통계',
              selected: currentIndex == 1,
              onTap: () => onTap(1),
            ),
            const SizedBox(width: _spacing),
            _NavItem(
              icon: Icons.restaurant_menu_outlined,
              label: '식단',
              selected: currentIndex == 2,
              onTap: () => onTap(2),
            ),
            const SizedBox(width: _spacing),
            _NavItem(
              icon: Icons.calendar_month_outlined,
              label: '기록',
              selected: currentIndex == 3,
              onTap: () => onTap(3),
            ),
            const SizedBox(width: _spacing),
            _NavItem(
              icon: Icons.settings_outlined,
              label: '설정',
              selected: currentIndex == 4,
              onTap: () => onTap(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = selected
        ? AppPalette.accent
        : isDark
        ? AppPalette.darkTextPrimary
        : AppPalette.textPrimary;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: SizedBox(
        width: 40,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 14,
                height: 1.5,
                color: color,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
