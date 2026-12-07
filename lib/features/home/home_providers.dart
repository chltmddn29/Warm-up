import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 경기 시작 시각. 아직 정하지 않았으면 null.
final matchTimeProvider = NotifierProvider<MatchTimeNotifier, DateTime?>(
  MatchTimeNotifier.new,
);

class MatchTimeNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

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
  }
}
