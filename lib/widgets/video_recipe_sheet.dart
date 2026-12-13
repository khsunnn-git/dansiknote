import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/saved_video.dart';
import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';

/// 유튜브 링크를 붙여넣어 영상 레시피를 저장하는 시트.
Future<void> showVideoRecipeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const VideoRecipeSheet(),
  );
}

class VideoRecipeSheet extends StatefulWidget {
  const VideoRecipeSheet({super.key});

  @override
  State<VideoRecipeSheet> createState() => _VideoRecipeSheetState();
}

class _VideoRecipeSheetState extends State<VideoRecipeSheet> {
  final _linkController = TextEditingController();
  final _titleController = TextEditingController();
  String? _videoId;

  @override
  void dispose() {
    _linkController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _onLinkChanged(String value) {
    setState(() => _videoId = SavedVideo.parseVideoId(value));
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      return;
    }
    _linkController.text = text;
    _onLinkChanged(text);
  }

  Future<void> _save() async {
    final videoId = _videoId;
    if (videoId == null) {
      return;
    }
    final title = _titleController.text.trim();
    final now = DateTime.now();
    await context.read<FastingProvider>().saveVideo(
      SavedVideo(
        id: now.microsecondsSinceEpoch.toString(),
        videoId: videoId,
        title: title.isEmpty ? '저장한 영상 레시피' : title,
        savedAt: now,
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('영상 레시피를 저장했어요.')));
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
    final linkText = _linkController.text.trim();
    final showError = linkText.isNotEmpty && _videoId == null;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            Text(
              '영상 레시피 추가하기',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '유튜브 앱에서 공유 → 링크 복사 후 붙여넣어 주세요.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontSize: 14, color: secondary),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _linkController,
              onChanged: _onLinkChanged,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: '유튜브 링크 (https://youtu.be/...)',
                errorText: showError ? '유튜브 영상 링크가 아니에요.' : null,
                suffixIcon: TextButton(
                  onPressed: _paste,
                  child: const Text('붙여넣기'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: '레시피 이름 (선택) 예: 양배추 두부 부침',
              ),
            ),
            if (_videoId != null) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    'https://i.ytimg.com/vi/$_videoId/mqdefault.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const ColoredBox(color: AppPalette.accentSurface),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: _videoId == null ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppPalette.accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  '저장',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
