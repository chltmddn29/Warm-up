import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/routine.dart';
import '../../core/providers.dart';
import '../../core/routine/routine_builder.dart';
import '../condition/condition_providers.dart';

/// 서버에서 루틴을 받고, 실패하면 내장 데이터로 계산한다 (F-03, F-07).
final routineProvider = FutureProvider.autoDispose<RoutineResult>((ref) async {
  final conditions = ref.read(conditionProvider);
  final stiff = conditions.stiffIds;
  final pain = conditions.painIds;
  try {
    final routine = await ref
        .read(apiProvider)
        .getRoutine(stiff: stiff, pain: pain);
    return RoutineResult(routine: routine, isOffline: false);
  } catch (_) {
    final routine = buildRoutine(
      ref.read(exerciseDataProvider),
      stiff: stiff,
      pain: pain,
    );
    return RoutineResult(routine: routine, isOffline: true);
  }
});

enum PlayerPhase { exercise, prepare, finished }

class PlayerState {
  const PlayerState({
    required this.steps,
    required this.index,
    required this.remaining,
    required this.phase,
    required this.paused,
    required this.elapsedSeconds,
  });

  final List<RoutineStep> steps;
  final int index;

  /// exercise 단계면 동작의 남은 초, prepare 단계면 준비 카운트.
  final int remaining;
  final PlayerPhase phase;
  final bool paused;
  final int elapsedSeconds;

  RoutineStep get current => steps[index];
  RoutineStep? get next => index + 1 < steps.length ? steps[index + 1] : null;
  bool get isLast => index == steps.length - 1;
  bool get isFinished => phase == PlayerPhase.finished;

  PlayerState copyWith({
    int? index,
    int? remaining,
    PlayerPhase? phase,
    bool? paused,
    int? elapsedSeconds,
  }) => PlayerState(
    steps: steps,
    index: index ?? this.index,
    remaining: remaining ?? this.remaining,
    phase: phase ?? this.phase,
    paused: paused ?? this.paused,
    elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
  );
}

/// 루틴 타이머 (F-05). routineProvider가 불러진 뒤에만 읽는다.
final routinePlayerProvider =
    NotifierProvider.autoDispose<RoutinePlayer, PlayerState>(RoutinePlayer.new);

class RoutinePlayer extends Notifier<PlayerState> {
  static const prepareSeconds = 3;

  Timer? _timer;

  @override
  PlayerState build() {
    final steps = ref.watch(routineProvider).requireValue.routine.steps;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    ref.onDispose(() => _timer?.cancel());
    return PlayerState(
      steps: steps,
      index: 0,
      remaining: steps.isEmpty ? 0 : steps.first.seconds,
      phase: steps.isEmpty ? PlayerPhase.finished : PlayerPhase.exercise,
      paused: false,
      elapsedSeconds: 0,
    );
  }

  void _tick() {
    final s = state;
    if (s.paused || s.isFinished) return;
    final elapsed = s.elapsedSeconds + 1;
    final remaining = s.remaining - 1;
    if (remaining > 0) {
      state = s.copyWith(remaining: remaining, elapsedSeconds: elapsed);
    } else if (s.phase == PlayerPhase.prepare) {
      state = s.copyWith(
        phase: PlayerPhase.exercise,
        remaining: s.current.seconds,
        elapsedSeconds: elapsed,
      );
    } else if (s.isLast) {
      _finish(s.copyWith(remaining: 0, elapsedSeconds: elapsed));
    } else {
      // 동작이 끝나면 다음 동작으로 넘어가 3초 준비 카운트부터 시작한다.
      state = s.copyWith(
        index: s.index + 1,
        phase: PlayerPhase.prepare,
        remaining: prepareSeconds,
        elapsedSeconds: elapsed,
      );
    }
  }

  void next() {
    if (state.isFinished) return;
    if (state.isLast) {
      _finish(state);
    } else {
      _goTo(state.index + 1);
    }
  }

  void previous() {
    if (state.isFinished) return;
    _goTo(state.index > 0 ? state.index - 1 : 0);
  }

  void togglePause() {
    if (state.isFinished) return;
    state = state.copyWith(paused: !state.paused);
  }

  void _goTo(int index) {
    state = state.copyWith(
      index: index,
      phase: PlayerPhase.exercise,
      remaining: state.steps[index].seconds,
    );
  }

  void _finish(PlayerState s) {
    _timer?.cancel();
    state = s.copyWith(phase: PlayerPhase.finished, paused: false);
  }
}
