/// 사용자가 직접 저장한 유튜브 영상 레시피.
class SavedVideo {
  const SavedVideo({
    required this.id,
    required this.videoId,
    required this.title,
    required this.savedAt,
  });

  final String id;
  final String videoId;
  final String title;
  final DateTime savedAt;

  String get thumbnailUrl => 'https://i.ytimg.com/vi/$videoId/mqdefault.jpg';
  String get videoUrl => 'https://www.youtube.com/watch?v=$videoId';

  Map<String, dynamic> toJson() => {
    'id': id,
    'videoId': videoId,
    'title': title,
    'savedAt': savedAt.toIso8601String(),
  };

  factory SavedVideo.fromJson(Map<String, dynamic> json) => SavedVideo(
    id: json['id'] as String,
    videoId: json['videoId'] as String,
    title: json['title'] as String? ?? '',
    savedAt:
        DateTime.tryParse(json['savedAt'] as String? ?? '') ?? DateTime.now(),
  );

  static final _idPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// 유튜브 링크에서 영상 id를 꺼내요. 못 찾으면 null.
  /// youtube.com/watch?v=, youtu.be/, /shorts/, /embed/, /live/ 형태를 받아요.
  static String? parseVideoId(String input) {
    final text = input.trim();
    if (_idPattern.hasMatch(text)) {
      return text;
    }
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    if (uri == null || uri.host.isEmpty) {
      return null;
    }
    final host = uri.host.toLowerCase().replaceFirst('www.', '');
    String? candidate;
    if (host == 'youtu.be') {
      candidate = uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
    } else if (host.endsWith('youtube.com')) {
      candidate = uri.queryParameters['v'];
      final segments = uri.pathSegments;
      if (candidate == null &&
          segments.length >= 2 &&
          const ['shorts', 'embed', 'live', 'v'].contains(segments.first)) {
        candidate = segments[1];
      }
    }
    if (candidate == null || !_idPattern.hasMatch(candidate)) {
      return null;
    }
    return candidate;
  }
}
