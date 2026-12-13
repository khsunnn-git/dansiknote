import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static const _fastingCompleteNotificationId = 1001;
  static const _fastingAlmostDoneNotificationId = 1002;

  /// 목표 시간 몇 분 전에 '곧 끝나요' 알림을 보낼지.
  static const almostDoneLeadTime = Duration(hours: 1);

  /// 중간 응원 알림 id는 1100부터 차례로 써요.
  static const _cheerNotificationBaseId = 1100;
  static const _maxCheerNotifications = 12;
  static const _cheerInterval = Duration(hours: 4);

  static const _cheerMessages = <String>[
    '잘하고 있어요! 몸이 공복에 적응하고 있어요.',
    '물 한 잔 마시고 계속 가봐요. 잘하고 있어요!',
    '어느새 여기까지 왔어요. 정말 잘하고 있어요!',
    '배고픔은 파도처럼 지나가요. 조금만 더 힘내요!',
  ];
  static const _channelId = 'fasting_complete';
  static const _channelName = '단식 목표 알림';
  static const _channelDescription = '단식 목표 시간이 다가오거나 끝났을 때 알려줍니다.';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) {
      return;
    }

    if (!_supportsNotifications) {
      _initialized = true;
      return;
    }

    tz.initializeTimeZones();
    await _configureLocalTimezone();

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _notifications.initialize(settings: initializationSettings);
    _initialized = true;
  }

  Future<void> scheduleFastingCompletionNotification({
    required DateTime startedAt,
    required DateTime scheduledAt,
    required int goalHours,
  }) async {
    await initialize();
    if (!_supportsNotifications) {
      return;
    }

    final permissionsGranted = await _requestPermissions();
    if (!permissionsGranted) {
      return;
    }

    final scheduledDate = tz.TZDateTime.from(scheduledAt, tz.local);
    final now = tz.TZDateTime.now(tz.local);
    if (!scheduledDate.isAfter(now)) {
      await cancelFastingCompletionNotification();
      return;
    }

    await _scheduleCheerNotifications(
      startedAt: tz.TZDateTime.from(startedAt, tz.local),
      goalAt: scheduledDate,
      now: now,
    );

    final almostDoneDate = scheduledDate.subtract(almostDoneLeadTime);
    if (almostDoneDate.isAfter(now)) {
      await _notifications.zonedSchedule(
        id: _fastingAlmostDoneNotificationId,
        title: '목표까지 1시간 남았어요',
        body: '$goalHours시간 단식이 곧 끝나요. 조금만 더 힘내요!',
        scheduledDate: almostDoneDate,
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'fasting_almost_done',
      );
    } else {
      await _notifications.cancel(id: _fastingAlmostDoneNotificationId);
    }

    await _notifications.zonedSchedule(
      id: _fastingCompleteNotificationId,
      title: '단식 목표를 달성했어요',
      body: '$goalHours시간 단식이 완료되었어요. 기록을 확인해보세요.',
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'fasting_complete',
    );
  }

  Future<void> cancelFastingCompletionNotification() async {
    if (!_initialized || !_supportsNotifications) {
      return;
    }

    await _notifications.cancel(id: _fastingCompleteNotificationId);
    await _notifications.cancel(id: _fastingAlmostDoneNotificationId);
    await _cancelCheerNotifications();
  }

  /// 단식 중간중간(4시간마다, 그리고 절반 지점) 응원 알림을 예약해요.
  /// 목표 1시간 전 알림과 겹치지 않도록 그 전까지만 보내요.
  Future<void> _scheduleCheerNotifications({
    required tz.TZDateTime startedAt,
    required tz.TZDateTime goalAt,
    required tz.TZDateTime now,
  }) async {
    await _cancelCheerNotifications();

    final cutoff = goalAt.subtract(almostDoneLeadTime);
    final total = goalAt.difference(startedAt);
    final halfway = startedAt.add(total ~/ 2);

    final times = <tz.TZDateTime>[];
    for (
      var at = startedAt.add(_cheerInterval);
      at.isBefore(cutoff);
      at = at.add(_cheerInterval)
    ) {
      times.add(at);
    }
    // 절반 지점이 다른 알림과 1시간 넘게 떨어져 있으면 따로 넣어요.
    final halfwayIsFar = times.every(
      (at) => at.difference(halfway).abs() > const Duration(hours: 1),
    );
    if (halfway.isBefore(cutoff) && halfwayIsFar) {
      times.add(halfway);
      times.sort();
    }

    var index = 0;
    for (final at in times) {
      if (index >= _maxCheerNotifications) {
        break;
      }
      if (!at.isAfter(now)) {
        continue;
      }
      final elapsedHours = at.difference(startedAt).inHours;
      final isHalfway = at == halfway;
      await _notifications.zonedSchedule(
        id: _cheerNotificationBaseId + index,
        title: isHalfway ? '벌써 절반 왔어요 🎉' : '$elapsedHours시간째 공복 중',
        body: isHalfway
            ? '목표의 절반을 지났어요. 정말 잘하고 있어요!'
            : _cheerMessages[index % _cheerMessages.length],
        scheduledDate: at,
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'fasting_cheer',
      );
      index++;
    }
  }

  Future<void> _cancelCheerNotifications() async {
    for (var i = 0; i < _maxCheerNotifications; i++) {
      await _notifications.cancel(id: _cheerNotificationBaseId + i);
    }
  }

  static const _notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  Future<void> _configureLocalTimezone() async {
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Seoul'));
    }
  }

  Future<bool> _requestPermissions() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final iosPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    final androidGranted =
        await androidPlugin?.requestNotificationsPermission() ?? true;
    final iosGranted =
        await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;

    return androidGranted && iosGranted;
  }

  bool get _supportsNotifications {
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }
}
