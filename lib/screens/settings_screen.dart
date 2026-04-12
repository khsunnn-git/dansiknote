import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/soft_gradient_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<FastingProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: provider.isInitialized
          ? SoftGradientBackground(
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SettingsHeader(),
                      const SizedBox(height: 24),
                      _SettingsCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '테마',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppPalette.darkTextPrimary
                                        : AppPalette.textPrimary,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _ThemeOptionButton(
                                  icon: Icons.light_mode_outlined,
                                  label: '라이트',
                                  selected:
                                      provider.settings.themePreference ==
                                      AppThemePreference.light,
                                  onTap: () {
                                    context
                                        .read<FastingProvider>()
                                        .setThemePreference(
                                          AppThemePreference.light,
                                        );
                                  },
                                ),
                                const SizedBox(width: 14),
                                _ThemeOptionButton(
                                  icon: Icons.dark_mode_outlined,
                                  label: '다크',
                                  selected:
                                      provider.settings.themePreference ==
                                      AppThemePreference.dark,
                                  onTap: () {
                                    context
                                        .read<FastingProvider>()
                                        .setThemePreference(
                                          AppThemePreference.dark,
                                        );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _SettingsCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '데이터',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppPalette.darkTextPrimary
                                        : AppPalette.textPrimary,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '체중 로그, 공복 로그 등 모든 기록을 초기화 합니다.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontSize: 14,
                                    height: 1.5,
                                    color: isDark
                                        ? AppPalette.darkTextSecondary
                                        : AppPalette.textSecondary,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 40,
                              child: FilledButton(
                                onPressed: () => _confirmReset(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: isDark
                                      ? AppPalette.white
                                      : AppPalette.textPrimary,
                                  foregroundColor: isDark
                                      ? AppPalette.textPrimary
                                      : AppPalette.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                child: SizedBox(
                                  height: 24,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.replay_rounded,
                                        size: 16,
                                        color: isDark
                                            ? AppPalette.textPrimary
                                            : AppPalette.surface,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '데이터 초기화',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: isDark
                                                  ? AppPalette.textPrimary
                                                  : AppPalette.surface,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _SettingsCard(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Text(
                              '앱 버전',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppPalette.darkTextPrimary
                                        : AppPalette.textPrimary,
                                  ),
                            ),
                            const Spacer(),
                            Text(
                              'v${provider.appVersion}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontSize: 14,
                                    height: 1.5,
                                    color: isDark
                                        ? AppPalette.darkTextSecondary
                                        : AppPalette.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('데이터를 초기화할까요?'),
          content: const Text('저장된 체중 기록과 공복 이력이 모두 삭제되고 기본 설정으로 돌아갑니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('초기화'),
            ),
          ],
        );
      },
    );

    if (approved != true || !context.mounted) {
      return;
    }

    await context.read<FastingProvider>().resetAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('앱 데이터가 초기화되었어요.')));
    }
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '설정',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: isDark ? AppPalette.darkTextPrimary : AppPalette.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '내 리듬에 맞게 앱을 조정해보세요.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: isDark
                ? AppPalette.darkTextSecondary
                : AppPalette.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.45 : 0.25),
            blurRadius: isDark ? 22 : 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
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
    final iconGap = label == '라이트' ? 5.0 : 4.0;
    final backgroundColor = selected
        ? AppPalette.accent
        : isDark
        ? AppPalette.surfaceMuted
        : const Color(0xFFD9D9D9);
    final foregroundColor = selected
        ? isDark
              ? AppPalette.textPrimary
              : AppPalette.surface
        : isDark
        ? AppPalette.darkTextPrimary
        : AppPalette.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 104,
          height: 40,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: foregroundColor),
              SizedBox(width: iconGap),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
