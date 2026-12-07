import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

const _matchTimeKey = 'match_time';
const _alarmEnabledKey = 'alarm_enabled';

/// 경기 몇 분 전에 알림을 보낼지.
const alarmLeadTime = Duration(minutes: 10);

/// 경기 시작 시각. 아직 정하지 않았거나 이미 지났으면 null.
/// 알림을 눌러 앱을 다시 열어도 보이도록 기기에 저장한다.
final matchTimeProvider = NotifierProvider<MatchTimeNotifier, DateTime?>(
  MatchTimeNotifier.new,
);

class MatchTimeNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_matchTimeKey);
    final time = saved == null ? null : DateTime.tryParse(saved);
    if (time == null || time.isBefore(DateTime.now())) return null;
    return time;
  }

  /// 고른 시각이 지금보다 이르면 내일 경기로 본다.
  void setTime(TimeOfDay time, {DateTime? now}) {
    final base = now ?? DateTime.now();
    var match = DateTime(
      base.year,
      base.month,
      base.day,
      time.hour,
      time.minute,
    );
    if (!match.isAfter(base)) match = match.add(const Duration(days: 1));
    state = match;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(_matchTimeKey, match.toIso8601String()),
    );
  }
}

enum AlarmResult {
  scheduled,
  turnedOff,
  needMatchTime,
  tooLate,
  permissionDenied,
  failed,
}

/// 10분 전 알림 스위치 (F-08). 경기 시간이 바뀌면 기존 알림을 취소하고 다시 예약한다.
final alarmEnabledProvider = NotifierProvider<AlarmNotifier, bool>(
  AlarmNotifier.new,
);

class AlarmNotifier extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(matchTimeProvider, (prev, next) {
      if (state && prev != next) unawaited(_reschedule(next));
    });
    final saved =
        ref.read(sharedPreferencesProvider).getBool(_alarmEnabledKey) ?? false;
    return saved && ref.read(matchTimeProvider) != null;
  }

  Future<AlarmResult> setEnabled(bool enabled, {DateTime? now}) async {
    final alarm = ref.read(matchAlarmProvider);
    if (!enabled) {
      await _safe(alarm.cancel);
      _save(false);
      return AlarmResult.turnedOff;
    }

    final match = ref.read(matchTimeProvider);
    if (match == null) return AlarmResult.needMatchTime;
    final alarmAt = match.subtract(alarmLeadTime);
    if (!alarmAt.isAfter(now ?? DateTime.now())) return AlarmResult.tooLate;

    try {
      if (!await alarm.requestPermission()) {
        _save(false);
        return AlarmResult.permissionDenied;
      }
      await alarm.schedule(alarmAt);
    } catch (_) {
      _save(false);
      return AlarmResult.failed;
    }
    _save(true);
    return AlarmResult.scheduled;
  }

  Future<void> _reschedule(DateTime? match) async {
    final alarm = ref.read(matchAlarmProvider);
    final alarmAt = match?.subtract(alarmLeadTime);
    if (alarmAt == null || !alarmAt.isAfter(DateTime.now())) {
      await _safe(alarm.cancel);
      _save(false);
      return;
    }
    try {
      await alarm.schedule(alarmAt);
    } catch (_) {
      _save(false);
    }
  }

  void _save(bool enabled) {
    state = enabled;
    unawaited(
      ref.read(sharedPreferencesProvider).setBool(_alarmEnabledKey, enabled),
    );
  }

  Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}
