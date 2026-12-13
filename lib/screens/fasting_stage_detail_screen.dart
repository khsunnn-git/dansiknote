import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/fasting_stage.dart';
import '../theme/app_palette.dart';
import '../widgets/soft_gradient_background.dart';

class FastingStageDetailScreen extends StatelessWidget {
  const FastingStageDetailScreen({super.key});

  void _goToHome(BuildContext context) {
    final navigator = Navigator.of(context);

    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }

    navigator.pushNamedAndRemoveUntil('/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => _goToHome(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.keyboard_arrow_left_rounded,
                            size: 20,
                            color: AppPalette.textPrimary,
                          ),
                          Text(
                            '돌아가기',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppPalette.textPrimary,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ...fastingStages.map(
                (stage) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _DetailStageCard(stage: stage),
                ),
              ),
              const SizedBox(height: 7),
              const _DetailReferencesSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailStageCard extends StatelessWidget {
  const _DetailStageCard({required this.stage});

  final FastingStage stage;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.45 : 0.08),
            blurRadius: isDark ? 22 : 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accentSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _compactRangeLabel(stage.rangeLabel),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppPalette.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  stage.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppPalette.darkTextPrimary
                        : AppPalette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            stage.details.join('\n'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 14,
              height: 1.5,
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _compactRangeLabel(String label) {
    return label.replaceAll('시간 이상', 'h~').replaceAll('시간', 'h');
  }
}

class _DetailReferencesSection extends StatelessWidget {
  const _DetailReferencesSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final references = healthReferencesForIds(featuredHealthReferenceIds);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppPalette.darkBorder
                : AppPalette.surfaceMuted.withValues(alpha: 0.8),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '출처 및 안내',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppPalette.darkTextPrimary
                  : AppPalette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...references.map(
            (reference) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DetailReferenceLink(reference: reference),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '카드 내용은 일반적인 건강 정보를 쉽게 풀어쓴 참고용 안내입니다.\n개인차가 크며, 증상이 있거나 기저질환·복용약이 있다면 의료진과 상담하세요.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w300,
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailReferenceLink extends StatelessWidget {
  const _DetailReferenceLink({required this.reference});

  final HealthReference reference;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openReference(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: AppPalette.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reference.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppPalette.darkTextSecondary
                            : AppPalette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reference.citation,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w300,
                        color: isDark
                            ? AppPalette.darkTextMuted
                            : AppPalette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openReference(BuildContext context) async {
    final uri = Uri.parse(reference.url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('출처 링크를 열 수 없어요.')));
    }
  }
}
