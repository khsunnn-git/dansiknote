import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_log.dart';
import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';

/// 식사를 간단히 기록하거나 고치는 시트.
Future<void> showMealLogSheet(
  BuildContext context, {
  MealLog? existing,
  DateTime? day,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => MealLogSheet(existing: existing, day: day),
  );
}

class MealLogSheet extends StatefulWidget {
  const MealLogSheet({super.key, this.existing, this.day});

  final MealLog? existing;

  /// 새 기록을 넣을 날짜. 오늘이 아니면 그 날 정오로 시작해요.
  final DateTime? day;

  @override
  State<MealLogSheet> createState() => _MealLogSheetState();
}

class _MealLogSheetState extends State<MealLogSheet> {
  static const _suggestions = [
    '두부 달걀 스크램블',
    '닭가슴살 샐러드',
    '잡곡밥 반 공기',
    '생선구이',
    '단백질 쉐이크',
    '그릭요거트',
    '과일',
    '견과류',
  ];

  final _controller = TextEditingController();
  late DateTime _eatenAt;
  late MealType _type;
  bool _hasProtein = false;
  bool _hasVeggies = false;
  bool _hadSweets = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _eatenAt = existing.eatenAt;
      _type = existing.type;
      _controller.text = existing.note;
      _hasProtein = existing.hasProtein;
      _hasVeggies = existing.hasVeggies;
      _hadSweets = existing.hadSweets;
    } else {
      final now = DateTime.now();
      final day = widget.day;
      final isToday =
          day == null ||
          (day.year == now.year &&
              day.month == now.month &&
              day.day == now.day);
      _eatenAt = isToday ? now : DateTime(day.year, day.month, day.day, 12);
      _type = MealType.guessFor(_eatenAt);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _primaryText =>
      _isDark ? AppPalette.darkTextPrimary : AppPalette.textPrimary;

  Color get _secondaryText =>
      _isDark ? AppPalette.darkTextSecondary : AppPalette.textSecondary;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_eatenAt),
    );
    if (picked == null) return;
    setState(() {
      _eatenAt = DateTime(
        _eatenAt.year,
        _eatenAt.month,
        _eatenAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _addSuggestion(String text) {
    final current = _controller.text.trim();
    _controller.text = current.isEmpty ? text : '$current, $text';
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    setState(() {});
  }

  Future<void> _save() async {
    final provider = context.read<FastingProvider>();
    final log = MealLog(
      id:
          widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      eatenAt: _eatenAt,
      type: _type,
      note: _controller.text.trim(),
      hasProtein: _hasProtein,
      hasVeggies: _hasVeggies,
      hadSweets: _hadSweets,
    );
    await provider.saveMealLog(log);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    await context.read<FastingProvider>().deleteMealLog(existing);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canSave =
        _controller.text.trim().isNotEmpty ||
        _hasProtein ||
        _hasVeggies ||
        _hadSweets;

    return Container(
      decoration: BoxDecoration(
        color: _isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppPalette.surfaceMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  _isEditing ? '식사 기록 고치기' : '뭐 먹었어요?',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _primaryText,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(
                    '${_eatenAt.hour.toString().padLeft(2, '0')}:'
                    '${_eatenAt.minute.toString().padLeft(2, '0')}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final type in MealType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _type == type,
                    showCheckmark: false,
                    selectedColor: AppPalette.accent,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _type == type ? AppPalette.white : _primaryText,
                    ),
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              autofocus: !_isEditing,
              textInputAction: TextInputAction.done,
              maxLines: 2,
              minLines: 1,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: '예: 잡곡밥 반 공기, 생선구이, 나물',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in _suggestions)
                  ActionChip(
                    label: Text(s),
                    labelStyle: TextStyle(fontSize: 13, color: _secondaryText),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _addSuggestion(s),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              '이번 끼니에',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CheckChip(
                  label: '단백질 먹었어요',
                  icon: Icons.set_meal_outlined,
                  selected: _hasProtein,
                  onTap: () => setState(() => _hasProtein = !_hasProtein),
                ),
                _CheckChip(
                  label: '채소 먹었어요',
                  icon: Icons.eco_outlined,
                  selected: _hasVeggies,
                  onTap: () => setState(() => _hasVeggies = !_hasVeggies),
                ),
                _CheckChip(
                  label: '단 것·밀가루',
                  icon: Icons.cookie_outlined,
                  selected: _hadSweets,
                  warning: true,
                  onTap: () => setState(() => _hadSweets = !_hadSweets),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                if (_isEditing) ...[
                  TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: AppPalette.destructiveText,
                    ),
                    child: const Text('삭제'),
                  ),
                  const Spacer(),
                ],
                Expanded(
                  flex: _isEditing ? 0 : 1,
                  child: FilledButton(
                    onPressed: canSave ? _save : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(140, 50),
                    ),
                    child: const Text('저장'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckChip extends StatelessWidget {
  const _CheckChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.warning = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool warning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = warning ? AppPalette.textSecondary : AppPalette.accent;
    final idleText = isDark
        ? AppPalette.darkTextPrimary
        : AppPalette.textPrimary;

    return Material(
      color: selected
          ? activeColor.withValues(alpha: 0.12)
          : (isDark ? AppPalette.darkCardHighlight : AppPalette.surface),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? activeColor : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? Icons.check_rounded : icon,
                size: 16,
                color: selected ? activeColor : idleText,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? activeColor : idleText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
