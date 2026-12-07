import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/area.dart';
import '../../core/models/session.dart';
import '../../core/providers.dart';
import '../condition/condition_providers.dart';
import '../home/home_providers.dart';

/// 끝난 워밍업 요약. 루틴 화면이 완료 직전에 채운다.
class CompletedWorkout {
  const CompletedWorkout({
    required this.elapsedSeconds,
    required this.stepCount,
    required this.conditions,
    required this.completedAt,
  });

  final int elapsedSeconds;
  final int stepCount;
  final Map<String, Condition> conditions;
  final DateTime completedAt;
}

final completedWorkoutProvider =
    NotifierProvider<CompletedWorkoutNotifier, CompletedWorkout?>(
      CompletedWorkoutNotifier.new,
    );

class CompletedWorkoutNotifier extends Notifier<CompletedWorkout?> {
  @override
  CompletedWorkout? build() => null;

  void set(CompletedWorkout workout) => state = workout;
}

/// 완료 기록 저장 (F-06). 실패하면 에러 상태로 두고 재시도·로컬 저장은 하지 않는다.
/// Riverpod 3의 자동 재시도도 끈다.
final sessionSaveProvider = FutureProvider.autoDispose<int>(
  retry: (_, _) => null,
  (ref) async {
    final workout = ref.read(completedWorkoutProvider);
    if (workout == null) throw StateError('완료한 워밍업이 없어요');
    return ref
        .read(apiProvider)
        .postSession(
          SessionRequest(
            matchTime: ref.read(matchTimeProvider),
            stiff: workout.conditions.stiffIds,
            pain: workout.conditions.painIds,
            totalSeconds: workout.elapsedSeconds,
            completedAt: workout.completedAt,
          ),
        );
  },
);
