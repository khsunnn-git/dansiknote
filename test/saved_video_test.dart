import 'package:fasting_log/models/saved_video.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('여러 형태의 유튜브 링크에서 영상 id를 꺼낸다', () {
    const id = 'NP5vh3RZlIM';
    for (final link in [
      'https://www.youtube.com/watch?v=$id',
      'https://m.youtube.com/watch?v=$id&t=30s',
      'https://youtu.be/$id?si=abc',
      'youtu.be/$id',
      'https://www.youtube.com/shorts/$id',
      'https://www.youtube.com/embed/$id',
      id,
    ]) {
      expect(SavedVideo.parseVideoId(link), id, reason: link);
    }
    expect(SavedVideo.parseVideoId('https://naver.com'), isNull);
    expect(SavedVideo.parseVideoId('그냥 글자'), isNull);
    expect(SavedVideo.parseVideoId('https://www.youtube.com/@dr_ywoo'), isNull);
  });

  test('저장한 영상은 JSON으로 저장하고 다시 읽는다', () {
    final video = SavedVideo(
      id: '1',
      videoId: 'NP5vh3RZlIM',
      title: '양배추 두부',
      savedAt: DateTime(2026, 12, 12, 14),
    );
    final restored = SavedVideo.fromJson(video.toJson());
    expect(restored.videoId, video.videoId);
    expect(restored.title, '양배추 두부');
    expect(restored.savedAt, video.savedAt);
  });
}
