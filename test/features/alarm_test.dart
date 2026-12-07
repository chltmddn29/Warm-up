import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/features/home/home_providers.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();
  final now = DateTime(2026, 12, 11, 16, 30);

  Future<ProviderContainer> createContainer(
    FakeMatchAlarm alarm, {
    Map<String, Object> prefs = const {},
  }) async {
    final container = ProviderContainer(
      overrides: testOverrides(
        data,
        FakeWarmupApi(data),
        prefs: await testPrefs(prefs),
        matchAlarm: alarm,
      ),
    );
    addTearDown(container.dispose);
    container.listen(alarmEnabledProvider, (_, _) {});
    return container;
  }

  test('경기 시간이 없으면 켤 수 없다', () async {
    final alarm = FakeMatchAlarm();
    final c = await createContainer(alarm);
    final result = await c
        .read(alarmEnabledProvider.notifier)
        .setEnabled(true, now: now);
    expect(result, AlarmResult.needMatchTime);
    expect(c.read(alarmEnabledProvider), isFalse);
    expect(alarm.permissionRequests, 0);
  });

  test('켜면 경기 10분 전으로 예약하고, 시간을 바꾸면 다시 예약한다', () async {
    final alarm = FakeMatchAlarm();
    final c = await createContainer(alarm);
    // 실제 현재 시각 기준 미래여야 다시 예약된다.
    final match = DateTime.now().add(const Duration(hours: 2));
    c.read(matchTimeProvider.notifier).setTime(TimeOfDay.fromDateTime(match));
    final setMatch = c.read(matchTimeProvider)!;

    final result = await c.read(alarmEnabledProvider.notifier).setEnabled(true);
    expect(result, AlarmResult.scheduled);
    expect(c.read(alarmEnabledProvider), isTrue);
    expect(alarm.scheduledAt, setMatch.subtract(alarmLeadTime));

    final later = setMatch.add(const Duration(minutes: 30));
    c.read(matchTimeProvider.notifier).setTime(TimeOfDay.fromDateTime(later));
    await Future<void>.delayed(Duration.zero);
    expect(
      alarm.scheduledAt,
      c.read(matchTimeProvider)!.subtract(alarmLeadTime),
    );
  });

  test('경기 10분 전이 지났으면 예약하지 않는다', () async {
    final alarm = FakeMatchAlarm();
    final c = await createContainer(alarm);
    c
        .read(matchTimeProvider.notifier)
        .setTime(const TimeOfDay(hour: 16, minute: 35), now: now);
    final result = await c
        .read(alarmEnabledProvider.notifier)
        .setEnabled(true, now: now);
    expect(result, AlarmResult.tooLate);
    expect(alarm.scheduledAt, isNull);
  });

  test('권한을 거부하면 꺼진 상태로 남는다', () async {
    final alarm = FakeMatchAlarm(grantPermission: false);
    final c = await createContainer(alarm);
    c
        .read(matchTimeProvider.notifier)
        .setTime(const TimeOfDay(hour: 19, minute: 0), now: now);
    final result = await c
        .read(alarmEnabledProvider.notifier)
        .setEnabled(true, now: now);
    expect(result, AlarmResult.permissionDenied);
    expect(c.read(alarmEnabledProvider), isFalse);
    expect(alarm.scheduledAt, isNull);
  });

  test('끄면 예약을 취소한다', () async {
    final alarm = FakeMatchAlarm()..scheduledAt = now;
    final c = await createContainer(alarm);
    await c.read(alarmEnabledProvider.notifier).setEnabled(false);
    expect(alarm.scheduledAt, isNull);
    expect(c.read(alarmEnabledProvider), isFalse);
  });

  test('저장된 경기 시간과 알림 상태를 다시 불러오고, 지난 경기는 버린다', () async {
    final future = DateTime.now().add(const Duration(hours: 1));
    var c = await createContainer(
      FakeMatchAlarm(),
      prefs: {'match_time': future.toIso8601String(), 'alarm_enabled': true},
    );
    expect(c.read(matchTimeProvider), future);
    expect(c.read(alarmEnabledProvider), isTrue);

    final past = DateTime.now().subtract(const Duration(hours: 1));
    c = await createContainer(
      FakeMatchAlarm(),
      prefs: {'match_time': past.toIso8601String(), 'alarm_enabled': true},
    );
    expect(c.read(matchTimeProvider), isNull);
    expect(c.read(alarmEnabledProvider), isFalse);
  });
}
