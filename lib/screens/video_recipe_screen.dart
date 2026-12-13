import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/soft_gradient_background.dart';

/// 레시피 화면 하나에 필요한 정보. 박용우·인기·저장 영상 모두 같은 모양으로 열어요.
class VideoRecipeEntry {
  const VideoRecipeEntry({
    required this.key,
    required this.videoId,
    required this.title,
    required this.subtitle,
    this.initialIngredients = '',
    this.initialSteps = '',
  });

  /// 메모와 숨김에 쓰는 고유 key.
  final String key;
  final String videoId;
  final String title;
  final String subtitle;

  /// 아직 적은 메모가 없을 때 재료·만드는 법 칸에 미리 채울 내용.
  final String initialIngredients;
  final String initialSteps;

  String get ingredientsKey => '$key#ingredients';
  String get stepsKey => '$key#steps';

  String get thumbnailUrl => 'https://i.ytimg.com/vi/$videoId/mqdefault.jpg';
  String get videoUrl => 'https://www.youtube.com/watch?v=$videoId';
}

/// 위에는 영상이 재생되고, 아래에는 레시피를 직접 적는 메모지가 있는 화면.
class VideoRecipeScreen extends StatefulWidget {
  const VideoRecipeScreen({super.key, required this.entry});

  final VideoRecipeEntry entry;

  @override
  State<VideoRecipeScreen> createState() => _VideoRecipeScreenState();
}

class _VideoRecipeScreenState extends State<VideoRecipeScreen> {
  late final YoutubePlayerController _player;
  late final TextEditingController _ingredients;
  late final TextEditingController _steps;
  late final FastingProvider _provider;
  Timer? _saveTimer;
  bool _saved = true;

  @override
  void initState() {
    super.initState();
    _provider = context.read<FastingProvider>();
    final entry = widget.entry;
    _ingredients = TextEditingController(
      text:
          _provider.recipeMemo(entry.ingredientsKey) ??
          entry.initialIngredients,
    );
    _steps = TextEditingController(
      text: _provider.recipeMemo(entry.stepsKey) ?? entry.initialSteps,
    );
    _player = YoutubePlayerController.fromVideoId(
      videoId: widget.entry.videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true,
        // 유튜브가 앱 안 재생을 막지 않도록 앱 id를 출처로 알려줘요.
        origin: 'https://com.pland.dansiknote',
      ),
    );
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    if (!_saved) {
      _saveMemos();
    }
    _player.close();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  void _onMemoChanged(String _) {
    setState(() => _saved = false);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _saveNow);
  }

  Future<void> _saveMemos() async {
    await _provider.saveRecipeMemo(
      widget.entry.ingredientsKey,
      _ingredients.text,
    );
    await _provider.saveRecipeMemo(widget.entry.stepsKey, _steps.text);
  }

  Future<void> _saveNow() async {
    await _saveMemos();
    if (mounted) {
      setState(() => _saved = true);
    }
  }

  Future<void> _openInYoutube() async {
    final launched = await launchUrl(
      Uri.parse(widget.entry.videoUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('링크를 열 수 없어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark
        ? AppPalette.darkTextPrimary
        : AppPalette.textPrimary;
    final secondary = isDark
        ? AppPalette.darkTextSecondary
        : AppPalette.textSecondary;
    final textTheme = Theme.of(context).textTheme;

    final player = YoutubePlayer(
      controller: _player,
      aspectRatio: 16 / 9,
      backgroundColor: Colors.black,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftGradientBackground(
        child: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.chevron_left_rounded),
                      label: const Text('레시피'),
                      style: TextButton.styleFrom(
                        foregroundColor: primary,
                        padding: const EdgeInsets.only(right: 8),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _openInYoutube,
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('유튜브에서 보기'),
                      style: TextButton.styleFrom(
                        foregroundColor: secondary,
                        textStyle: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: player,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.entry.title,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.entry.subtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _MemoHeader(title: '재료', trailing: _saved ? '저장됨' : '저장 중…'),
                const SizedBox(height: 8),
                _MemoPaper(
                  controller: _ingredients,
                  onChanged: _onMemoChanged,
                  isDark: isDark,
                  minLines: 5,
                  hint: '재료를 적어보세요.',
                ),
                const SizedBox(height: 20),
                const _MemoHeader(title: '만드는 법'),
                const SizedBox(height: 8),
                _MemoPaper(
                  controller: _steps,
                  onChanged: _onMemoChanged,
                  isDark: isDark,
                  minLines: 8,
                  hint: '레시피를 적어보세요.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MemoHeader extends StatelessWidget {
  const _MemoHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppPalette.darkTextPrimary
                  : AppPalette.textPrimary,
            ),
          ),
        ),
        const Spacer(),
        if (trailing != null)
          Text(
            trailing!,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.textSecondary,
            ),
          ),
      ],
    );
  }
}

/// 줄이 그어진 메모지 모양 입력칸.
class _MemoPaper extends StatelessWidget {
  const _MemoPaper({
    required this.controller,
    required this.onChanged,
    required this.isDark,
    required this.minLines,
    required this.hint,
  });

  final int minLines;
  final String hint;

  static const _fontSize = 15.0;
  static const _lineHeight = 1.8;
  static const _topPadding = 14.0;

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final paper = isDark ? AppPalette.darkCardBackground : AppPalette.memoPaper;
    final line = isDark
        ? AppPalette.darkTextSecondary.withValues(alpha: 0.18)
        : AppPalette.accent.withValues(alpha: 0.16);

    return Container(
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.42 : 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: CustomPaint(
          painter: _RuledLinesPainter(
            color: line,
            top: _topPadding,
            spacing: _fontSize * _lineHeight,
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            maxLines: null,
            minLines: minLines,
            keyboardType: TextInputType.multiline,
            style: TextStyle(
              fontSize: _fontSize,
              height: _lineHeight,
              color: isDark
                  ? AppPalette.darkTextPrimary
                  : AppPalette.textPrimary,
            ),
            strutStyle: const StrutStyle(
              fontSize: _fontSize,
              height: _lineHeight,
              forceStrutHeight: true,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: _fontSize,
                height: _lineHeight,
                color: isDark
                    ? AppPalette.darkTextSecondary
                    : AppPalette.textSecondary,
              ),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(
                20,
                _topPadding,
                20,
                20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RuledLinesPainter extends CustomPainter {
  const _RuledLinesPainter({
    required this.color,
    required this.top,
    required this.spacing,
  });

  final Color color;
  final double top;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var y = top + spacing; y < size.height - 8; y += spacing) {
      canvas.drawLine(Offset(16, y), Offset(size.width - 16, y), paint);
    }
  }

  @override
  bool shouldRepaint(_RuledLinesPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.top != top ||
      oldDelegate.spacing != spacing;
}
