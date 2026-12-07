import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// 경기 10분 전 로컬 알림 (F-08). 서버 없이 기기에서 예약한다.
/// 테스트에서는 가짜로 override한다.
abstract class MatchAlarm {
  Future<void> init();

  /// 알림 권한을 요청하고 허용 여부를 돌려준다.
  Future<bool> requestPermission();

  Future<void> schedule(DateTime at);

  Future<void> cancel();
}

class LocalMatchAlarm implements MatchAlarm {
  static const _notificationId = 1;

  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> init() async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // 권한은 스위치를 켤 때 요청한다.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(alert: true, sound: true) ?? false;
    }
    final android = _android;
    if (android == null) return false;
    final granted = await android.requestNotificationsPermission() ?? false;
    if (!granted) return false;
    // 정확한 알람 권한이 없으면 설정 화면으로 한 번 안내한다. 거부해도 대략적인 시각으로 예약한다.
    if (await android.canScheduleExactNotifications() != true) {
      await android.requestExactAlarmsPermission();
    }
    return true;
  }

  @override
  Future<void> schedule(DateTime at) async {
    await cancel();
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    await _plugin.zonedSchedule(
      id: _notificationId,
      // 절대 시각을 그대로 옮기므로 기기 시간대와 상관없다.
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      title: '경기 10분 전이에요',
      body: '워밍업을 시작해 볼까요? 5분이면 충분해요.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'match_alarm',
          '경기 알림',
          channelDescription: '경기 10분 전 워밍업 알림',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel() => _plugin.cancel(id: _notificationId);
}
