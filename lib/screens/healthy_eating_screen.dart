import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/healthy_eating_guide.dart';
import '../models/meal_log.dart';
import '../models/personal_guide.dart';
import '../models/saved_video.dart';
import '../models/user_profile.dart';
import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/meal_log_sheet.dart';
import 'video_recipe_screen.dart';
import '../widgets/video_recipe_sheet.dart';
import '../widgets/soft_gradient_background.dart';

enum _GuideSection { food, shake, recipe, reset, exercise }

extension on _GuideSection {
  String get label => switch (this) {
    _GuideSection.food => '음식',
    _GuideSection.shake => '쉐이크',
    _GuideSection.recipe => '레시피',
    _GuideSection.reset => '리셋',
    _GuideSection.exercise => '운동',
  };

  IconData get icon => switch (this) {
    _GuideSection.food => Icons.eco_outlined,
    _GuideSection.shake => Icons.local_drink_outlined,
    _GuideSection.recipe => Icons.restaurant_outlined,
    _GuideSection.reset => Icons.restart_alt_rounded,
    _GuideSection.exercise => Icons.directions_walk_rounded,
  };
}

/// 건강하게 먹도록 돕는 식단 탭.
class HealthyEatingScreen extends StatefulWidget {
  const HealthyEatingScreen({super.key});

  @override
  State<HealthyEatingScreen> createState() => _HealthyEatingScreenState();
}

class _HealthyEatingScreenState extends State<HealthyEatingScreen> {
  static const _previewSection = int.fromEnvironment('MEAL_SECTION');

  _GuideSection _section = _GuideSection
      .values[_previewSection.clamp(0, _GuideSection.values.length - 1)];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
            children: [
              const _Header(),
              const SizedBox(height: 20),
              const _PersonalTipsCard(),
              const SizedBox(height: 16),
              const _MealDiaryCard(),
              const SizedBox(height: 16),
              const _PlateCard(),
              const SizedBox(height: 20),
              _SectionTabs(
                selected: _section,
                onSelected: (value) => setState(() => _section = value),
              ),
              const SizedBox(height: 16),
              switch (_section) {
                _GuideSection.food => const _FoodSection(),
                _GuideSection.shake => const _ShakeSection(),
                _GuideSection.recipe => const _RecipeSection(),
                _GuideSection.reset => const _ResetSection(),
                _GuideSection.exercise => const _ExerciseSection(),
              },
              const SizedBox(height: 24),
              const _DisclaimerCard(),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared styling

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color _primaryText(BuildContext context) =>
    _isDark(context) ? AppPalette.darkTextPrimary : AppPalette.textPrimary;

Color _secondaryText(BuildContext context) =>
    _isDark(context) ? AppPalette.darkTextSecondary : AppPalette.textSecondary;

Color _mutedText(BuildContext context) =>
    _isDark(context) ? AppPalette.darkTextMuted : AppPalette.textMuted;

Color _chipBackground(BuildContext context) =>
    _isDark(context) ? AppPalette.darkCardHighlight : AppPalette.surface;

BoxDecoration _cardDecoration(BuildContext context) {
  final isDark = _isDark(context);
  return BoxDecoration(
    color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: (isDark ? AppPalette.darkShadow : AppPalette.shadow).withValues(
          alpha: isDark ? 0.45 : 0.12,
        ),
        blurRadius: isDark ? 22 : 16,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.title, this.trailing});

  final String? title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _primaryText(context),
                    ),
                  ),
                ),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.accent,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text, {this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: icon == null
                ? Container(
                    margin: const EdgeInsets.only(top: 4, right: 2),
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppPalette.accent,
                      shape: BoxShape.circle,
                    ),
                  )
                : Icon(icon, size: 14, color: AppPalette.accent),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: _primaryText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.highlighted = false});

  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted
            ? AppPalette.accentSurface
            : _chipBackground(context),
        borderRadius: BorderRadius.circular(999),
        border: highlighted
            ? Border.all(color: AppPalette.accent.withValues(alpha: 0.45))
            : null,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: highlighted ? AppPalette.accent : _primaryText(context),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header and plate summary

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '건강하게 먹기',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: _primaryText(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            switch (context.watch<FastingProvider>().profile.goal) {
              HealthGoal.loseWeight => '굶지 않고, 잘 골라 먹으면서 천천히 빼요',
              HealthGoal.stayHealthy => '잘 골라 먹는 습관을 하나씩 만들어요',
              HealthGoal.buildMuscle => '단백질을 챙기면서 근육을 키워요',
            },
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 15,
              color: _secondaryText(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalTipsCard extends StatelessWidget {
  const _PersonalTipsCard();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FastingProvider>();
    final profile = provider.profile;
    final guide = PersonalGuide(profile);
    final tips = guide.tips();

    return _Card(
      title: '나에게 맞춘 안내',
      trailing: '설정에서 바꿀 수 있어요',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Pill('단식 ${profile.fastingExperience.label}', highlighted: true),
              _Pill('운동 ${profile.exerciseHabit.label}', highlighted: true),
              _Pill(profile.goal.label, highlighted: true),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < tips.length; i++)
            _StepTile(
              number: i + 1,
              title: tips[i].title,
              body: tips[i].body,
              isLast: i == tips.length - 1,
            ),
          if (guide.suggestsShorterGoal(provider.selectedGoalHours)) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  await context.read<FastingProvider>().setGoalHours(
                    PersonalGuide.beginnerGoalHours,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('공복 목표를 12시간으로 바꿨어요.')),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
                child: Text(
                  '공복 목표 ${provider.selectedGoalHours}시간 → '
                  '${PersonalGuide.beginnerGoalHours}시간으로 시작하기',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MealDiaryCard extends StatefulWidget {
  const _MealDiaryCard();

  @override
  State<_MealDiaryCard> createState() => _MealDiaryCardState();
}

class _MealDiaryCardState extends State<_MealDiaryCard> {
  DateTime _day = _today();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _isToday => _day == _today();

  void _shiftDay(int delta) {
    final next = DateTime(_day.year, _day.month, _day.day + delta);
    if (next.isAfter(_today())) return;
    setState(() => _day = next);
  }

  String _dayLabel() {
    if (_isToday) return '오늘 먹은 것';
    final yesterday = _today().subtract(const Duration(days: 1));
    if (_day == yesterday) return '어제 먹은 것';
    return '${_day.month}월 ${_day.day}일에 먹은 것';
  }

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<FastingProvider>().mealLogsOn(_day);
    final protein = logs.where((l) => l.hasProtein).length;
    final veggies = logs.where((l) => l.hasVeggies).length;
    final sweets = logs.where((l) => l.hadSweets).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _dayLabel(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _primaryText(context),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftDay(-1),
                icon: const Icon(Icons.chevron_left_rounded),
                color: _secondaryText(context),
                tooltip: '전날',
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _isToday ? null : () => _shiftDay(1),
                icon: const Icon(Icons.chevron_right_rounded),
                color: _secondaryText(context),
                tooltip: '다음 날',
              ),
            ],
          ),
          if (logs.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 8),
              child: Text(
                [
                  '단백질 $protein/${logs.length}끼',
                  '채소 $veggies/${logs.length}끼',
                  if (sweets > 0) '단 것 $sweets번',
                ].join(' · '),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.accent,
                ),
              ),
            ),
            for (final log in logs) _MealLogRow(log: log),
          ] else
            Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 8),
              child: Text(
                '아직 기록이 없어요. 한 줄만 적어도 충분해요.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: _secondaryText(context),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => showMealLogSheet(context, day: _day),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('식사 기록하기'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealLogRow extends StatelessWidget {
  const _MealLogRow({required this.log});

  final MealLog log;

  @override
  Widget build(BuildContext context) {
    final time =
        '${log.eatenAt.hour.toString().padLeft(2, '0')}:'
        '${log.eatenAt.minute.toString().padLeft(2, '0')}';
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => showMealLogSheet(context, existing: log),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 52,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.type.label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.accent,
                    ),
                  ),
                  Text(
                    time,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: _mutedText(context),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(
                log.note.isEmpty ? '메모 없음' : log.note,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: log.note.isEmpty
                      ? _mutedText(context)
                      : _primaryText(context),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (log.hasProtein)
              const _TagIcon(icon: Icons.set_meal_outlined, tooltip: '단백질'),
            if (log.hasVeggies)
              const _TagIcon(icon: Icons.eco_outlined, tooltip: '채소'),
            if (log.hadSweets)
              const _TagIcon(
                icon: Icons.cookie_outlined,
                tooltip: '단 것·밀가루',
                muted: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _TagIcon extends StatelessWidget {
  const _TagIcon({
    required this.icon,
    required this.tooltip,
    this.muted = false,
  });

  final IconData icon;
  final String tooltip;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: tooltip,
        child: Icon(
          icon,
          size: 18,
          color: muted ? _mutedText(context) : AppPalette.accent,
        ),
      ),
    );
  }
}

class _PlateCard extends StatelessWidget {
  const _PlateCard();

  static const _icons = [
    Icons.eco_outlined,
    Icons.set_meal_outlined,
    Icons.rice_bowl_outlined,
    Icons.water_drop_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final rules = PersonalGuide(
      context.watch<FastingProvider>().profile,
    ).plateRules();
    return _Card(
      title: '한 끼 접시 이렇게 채워요',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rules.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _isDark(context)
                          ? AppPalette.darkCardHighlight
                          : AppPalette.accentSurface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_icons[i], size: 18, color: AppPalette.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rules[i].title,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _primaryText(context),
                              ),
                        ),
                        Text(
                          rules[i].body,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 13,
                                color: _secondaryText(context),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
          for (final habit in HealthyEatingGuide.dailyHabits) _Bullet(habit),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isDark(context)
            ? AppPalette.darkCardHighlight
            : AppPalette.accentSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppPalette.accent),
          const SizedBox(width: 8),
          SizedBox(
            width: 40,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppPalette.accent,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 13,
                color: _primaryText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTabs extends StatelessWidget {
  const _SectionTabs({required this.selected, required this.onSelected});

  final _GuideSection selected;
  final ValueChanged<_GuideSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          for (final section in _GuideSection.values)
            Expanded(
              child: _SectionTab(
                section: section,
                selected: section == selected,
                onTap: () => onSelected(section),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final _GuideSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppPalette.white : _secondaryText(context);
    return Material(
      color: selected ? AppPalette.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Icon(section.icon, size: 20, color: color),
              const SizedBox(height: 2),
              Text(
                section.label,
                maxLines: 1,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppPalette.white : _primaryText(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sections

class _FoodSection extends StatelessWidget {
  const _FoodSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Card(
          title: '자주 먹으면 좋아요',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final group in HealthyEatingGuide.goodFoods) ...[
                Row(
                  children: [
                    Text(
                      group.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _secondaryText(context),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      group.hint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppPalette.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final item in group.items) _Pill(item)],
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: '줄이면 좋아요',
          trailing: '가끔은 괜찮아요',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in HealthyEatingGuide.reduceFoods) _Pill(item),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: '요리할 때',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final tip in HealthyEatingGuide.cookingTips) _Bullet(tip),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShakeSection extends StatelessWidget {
  const _ShakeSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Card(
          title: '단백질 쉐이크, 이럴 때 좋아요',
          child: Text(
            HealthyEatingGuide.shakeIntro,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: _secondaryText(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: '쉐이크 고르는 법',
          child: Column(
            children: [
              for (final item in HealthyEatingGuide.shakeChecklist)
                _Bullet(item, icon: Icons.check_circle_outline),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final shake in HealthyEatingGuide.shakes) ...[
          _Card(
            title: shake.name,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final i in shake.ingredients) _Pill(i)],
                ),
                const SizedBox(height: 10),
                Text(
                  shake.tip,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: _secondaryText(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _RecipeSection extends StatelessWidget {
  const _RecipeSection();

  @override
  Widget build(BuildContext context) {
    final parkEntries = [
      for (final recipe in HealthyEatingGuide.recipes)
        VideoRecipeEntry(
          key: 'park:${recipe.name}',
          videoId: recipe.videoId,
          title: recipe.name,
          subtitle: '박용우 · ${recipe.tag}',
          initialIngredients: [
            for (final item in recipe.ingredients) '- $item',
          ].join('\n'),
          initialSteps: [
            for (var i = 0; i < recipe.steps.length; i++)
              '${i + 1}. ${recipe.steps[i]}',
          ].join('\n'),
        ),
    ];
    final popularEntries = [
      for (final video in HealthyEatingGuide.youtubeRecipes)
        VideoRecipeEntry(
          key: 'yt:${video.videoId}',
          videoId: video.videoId,
          title: video.title,
          subtitle: '${video.channel} · 조회수 ${video.views}',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DefaultRecipeGroup(
          title: '유튜브 인기 다이어트 레시피',
          subtitle: '박용우 박사 레시피와 조회수가 많은 영상이에요. 보기 싫은 건 왼쪽으로 밀어서 지워요.',
          entries: [...parkEntries, ...popularEntries],
        ),
        const SizedBox(height: 24),
        const _SavedVideoSection(),
      ],
    );
  }
}

/// 앱에 기본으로 들어 있는 레시피 묶음. 지운 건 숨기고 다시 되돌릴 수 있어요.
class _DefaultRecipeGroup extends StatelessWidget {
  const _DefaultRecipeGroup({
    required this.title,
    required this.subtitle,
    required this.entries,
  });

  final String title;
  final String subtitle;
  final List<VideoRecipeEntry> entries;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FastingProvider>();
    final hidden = provider.hiddenRecipes;
    final visible = entries.where((e) => !hidden.contains(e.key)).toList();
    final hiddenKeys = [
      for (final e in entries)
        if (hidden.contains(e.key)) e.key,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RecipeGroupTitle(title: title, subtitle: subtitle),
        if (visible.isNotEmpty)
          _RecipeListCard(
            children: [
              for (final entry in visible)
                _RecipeRow(
                  entry: entry,
                  onDelete: () =>
                      context.read<FastingProvider>().hideRecipe(entry.key),
                ),
            ],
          ),
        if (hiddenKeys.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () =>
                  context.read<FastingProvider>().restoreRecipes(hiddenKeys),
              style: TextButton.styleFrom(
                foregroundColor: _secondaryText(context),
                textStyle: const TextStyle(fontSize: 13),
                minimumSize: const Size(0, 36),
              ),
              child: Text('지운 레시피 다시 보기 (${hiddenKeys.length})'),
            ),
          ),
      ],
    );
  }
}

class _SavedVideoSection extends StatelessWidget {
  const _SavedVideoSection();

  Future<void> _confirmDelete(BuildContext context, SavedVideo video) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('저장한 영상을 지울까요?'),
        content: Text(video.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppPalette.accent),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final provider = context.read<FastingProvider>();
      await provider.deleteVideo(video);
      await provider.deleteRecipeMemos('saved:${video.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final videos = context.watch<FastingProvider>().savedVideos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _RecipeGroupTitle(
          title: '내가 저장한 영상 레시피',
          subtitle: '유튜브에서 마음에 든 영상을 링크로 저장해 두고 언제든 다시 보세요.',
        ),
        if (videos.isNotEmpty) ...[
          _RecipeListCard(
            children: [
              for (final video in videos)
                _RecipeRow(
                  entry: VideoRecipeEntry(
                    key: 'saved:${video.id}',
                    videoId: video.videoId,
                    title: video.title,
                    subtitle:
                        '${video.savedAt.month}월 ${video.savedAt.day}일 저장',
                  ),
                  onDelete: () => _confirmDelete(context, video),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () => showVideoRecipeSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('영상 레시피 추가하기'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppPalette.accent,
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? null
                  : AppPalette.white,
              side: const BorderSide(color: AppPalette.accent),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecipeGroupTitle extends StatelessWidget {
  const _RecipeGroupTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _primaryText(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              height: 1.4,
              color: _secondaryText(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeListCard extends StatelessWidget {
  const _RecipeListCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: children),
        ),
      ),
    );
  }
}

/// 세 목록이 함께 쓰는 한 줄. 누르면 영상 + 메모 화면, 왼쪽으로 밀면 삭제.
class _RecipeRow extends StatelessWidget {
  const _RecipeRow({required this.entry, required this.onDelete});

  final VideoRecipeEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Slidable(
      key: ValueKey(entry.key),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.22,
        children: [
          CustomSlidableAction(
            onPressed: (_) => onDelete(),
            autoClose: true,
            backgroundColor: isDark
                ? AppPalette.accent
                : AppPalette.destructiveSurface,
            child: Text(
              '삭제',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? AppPalette.white : AppPalette.destructiveText,
              ),
            ),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VideoRecipeScreen(entry: entry),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 112,
                  height: 63,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _NetworkPhoto(
                        url: entry.thumbnailUrl,
                        label: '${entry.title} 썸네일',
                      ),
                      const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: _primaryText(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: _secondaryText(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _secondaryText(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetworkPhoto extends StatelessWidget {
  const _NetworkPhoto({required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: label,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _RecipePhotoPlaceholder(),
      errorBuilder: (context, error, stack) => const _RecipePhotoPlaceholder(),
    );
  }
}

class _RecipePhotoPlaceholder extends StatelessWidget {
  const _RecipePhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.accent.withValues(alpha: 0.08),
      child: const Center(
        child: Icon(
          Icons.restaurant_menu_outlined,
          size: 32,
          color: AppPalette.accent,
        ),
      ),
    );
  }
}

class _ResetSection extends StatelessWidget {
  const _ResetSection();

  @override
  Widget build(BuildContext context) {
    const steps = HealthyEatingGuide.resetSteps;
    return Column(
      children: [
        _Card(
          title: '많이 먹었거나 계획에서 벗어났다면',
          child: Column(
            children: [
              for (var i = 0; i < steps.length; i++)
                _StepTile(
                  number: i + 1,
                  title: steps[i].title,
                  body: steps[i].body,
                  isLast: i == steps.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: '리셋 식단 예시',
          child: Column(
            children: [
              for (final meal in HealthyEatingGuide.resetMeals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 84,
                        child: Text(
                          meal.when,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.accent,
                              ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          meal.menu,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 14,
                                color: _primaryText(context),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.title,
    required this.body,
    required this.isLast,
  });

  final int number;
  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppPalette.accentSurface,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppPalette.accent,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _primaryText(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: _secondaryText(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseSection extends StatelessWidget {
  const _ExerciseSection();

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<FastingProvider>().profile;
    final guide = PersonalGuide(profile);
    return Column(
      children: [
        _Card(
          title: switch (profile.exerciseHabit) {
            ExerciseHabit.rarely => '근육 지키며 천천히 빼기',
            ExerciseHabit.sometimes => '걷기에 근력 더하기',
            ExerciseHabit.regular => '운동과 공복 같이 하기',
          },
          child: Text(
            guide.exerciseIntro,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: _secondaryText(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final level in guide.exerciseLevels()) ...[
          _Card(
            title: level.title,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.directions_walk_rounded,
                  label: '걷기',
                  value: level.walking,
                ),
                const SizedBox(height: 10),
                _InfoRow(
                  icon: Icons.fitness_center_rounded,
                  label: '근력',
                  value: level.strength,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        _Card(
          title: '집에서 하는 맨몸 근력',
          trailing: '도구 없이 15분',
          child: Column(
            children: [
              for (final move in guide.exerciseMoves())
                _ExerciseTile(move: move),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          title: '이것만 기억해요',
          child: Column(
            children: [
              for (final c in guide.exerciseCautions())
                _Bullet(c, icon: Icons.info_outline),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.move});

  final ExerciseMove move;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  move.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _primaryText(context),
                  ),
                ),
              ),
              _Pill(move.dose, highlighted: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            move.how,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: _secondaryText(context),
            ),
          ),
          if (move.easier != null)
            Text(
              '쉽게: ${move.easier}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: _mutedText(context),
              ),
            ),
        ],
      ),
    );
  }
}

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard();

  Future<void> _open(BuildContext context, String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('링크를 열 수 없어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            HealthyEatingGuide.disclaimer,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: _mutedText(context),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '참고 자료',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _secondaryText(context),
            ),
          ),
          for (final source in HealthyEatingGuide.sources)
            InkWell(
              onTap: () => _open(context, source.url),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  source.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppPalette.accent,
                    decoration: TextDecoration.underline,
                    decorationColor: AppPalette.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
