import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/texts.dart';
import '../../core/format.dart';
import '../../core/device/screen_awake.dart';
import '../../core/models/routine.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../complete/complete_providers.dart';
import '../condition/condition_providers.dart';
import 'exercise_figure.dart';
import 'routine_providers.dart';

/// ③ 루틴 진행 (F-03, F-05, F-07).
class RoutineScreen extends ConsumerWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(routineProvider, (prev, next) {
      if (prev?.hasValue != true && next.value?.isOffline == true) {
        // 아래쪽 이전/일시정지/다음 버튼을 가리지 않도록 버튼 위에 띄운다.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppTexts.offlineRoutine),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.fromLTRB(20, 0, 20, 150),
          ),
        );
      }
    });

    final routine = ref.watch(routineProvider);
    return Scaffold(
      body: SafeArea(
        child: switch (routine) {
          AsyncData(:final value) => _PlayerView(routine: value.routine),
          AsyncError() => const Center(child: Text('루틴을 불러오지 못했어요')),
          _ => const _Loading(),
        },
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('오늘 루틴을 만들고 있어요', style: TextStyle(color: AppColors.subText)),
        ],
      ),
    );
  }
}

class _PlayerView extends ConsumerStatefulWidget {
  const _PlayerView({required this.routine});

  final Routine routine;

  @override
  ConsumerState<_PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends ConsumerState<_PlayerView> {
  // dispose에서는 ref를 쓸 수 없어 미리 잡아 둔다.
  late final ScreenAwake _screenAwake = ref.read(screenAwakeProvider);

  @override
  void initState() {
    super.initState();
    // 루틴을 따라 하는 동안 화면이 꺼지지 않게 한다.
    unawaited(_screenAwake.enable());
  }

  @override
  void dispose() {
    unawaited(_screenAwake.disable());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routine = widget.routine;
    ref.listen(routinePlayerProvider, (prev, next) {
      if (prev?.phase == PlayerPhase.exercise &&
          next.phase == PlayerPhase.prepare) {
        HapticFeedback.mediumImpact();
      }
      if (prev?.isFinished != true && next.isFinished) {
        _complete(next);
      }
    });

    final player = ref.watch(routinePlayerProvider);
    if (player.isFinished) return const SizedBox.shrink();
    final data = ref.watch(exerciseDataProvider);
    final step = player.current;
    final controller = ref.read(routinePlayerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => context.pop(),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.subText,
                  minimumSize: const Size(44, 44),
                  padding: EdgeInsets.zero,
                ),
                child: const Text('← 상태 다시 선택', style: TextStyle(fontSize: 15)),
              ),
              Text(
                '${player.index + 1} / ${player.steps.length}',
                key: const Key('routine_progress'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ProgressBar(count: player.steps.length, done: player.index + 1),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (routine.notices.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SkippedNotice(
                      names: [
                        for (final n in routine.notices) data.areaName(n.area),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  _Badge(
                    step.isCommon ? '공통 동작' : '${data.areaName(step.area!)} 보강',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    step.name,
                    key: const Key('routine_step_name'),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 190,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ExerciseFigure(
                            key: const Key('routine_figure'),
                            exerciseId: step.id,
                            label: '${step.name} 자세',
                            playing:
                                !player.paused &&
                                player.phase == PlayerPhase.exercise,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _TimerRing(player: player),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    step.description,
                    style: const TextStyle(fontSize: 16, height: 1.6),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.caution,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.subText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    AppTexts.stopIfPain,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warn,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            player.next != null ? '다음: ${player.next!.name}' : '마지막 동작이에요',
            style: const TextStyle(fontSize: 14, color: AppColors.subText),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ControlButton(
                  key: const Key('routine_previous'),
                  label: '이전',
                  onPressed: player.index > 0 ? controller.previous : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ControlButton(
                  key: const Key('routine_pause'),
                  label: player.paused ? '계속' : '일시정지',
                  onPressed: controller.togglePause,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  key: const Key('routine_next'),
                  onPressed: controller.next,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(player.isLast ? '완료' : '다음'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _complete(PlayerState player) {
    ref
        .read(completedWorkoutProvider.notifier)
        .set(
          CompletedWorkout(
            elapsedSeconds: player.elapsedSeconds,
            stepCount: player.steps.length,
            conditions: ref.read(conditionProvider),
            completedAt: DateTime.now(),
          ),
        );
    context.go('/complete');
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.count, required this.done});

  final int count;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < done ? AppColors.accent : AppColors.divider,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SkippedNotice extends StatelessWidget {
  const _SkippedNotice({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final joined = names.join(', ');
    return Text(
      '$joined${objectParticle(names.last)} 쓰는 동작은 오늘 건너뛰었어요.',
      key: const Key('routine_skipped_notice'),
      style: const TextStyle(fontSize: 13, color: AppColors.warnText),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.outline, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.subText,
        ),
      ),
    );
  }
}

class _TimerRing extends StatelessWidget {
  const _TimerRing({required this.player});

  final PlayerState player;

  @override
  Widget build(BuildContext context) {
    final preparing = player.phase == PlayerPhase.prepare;
    final total = preparing
        ? RoutinePlayer.prepareSeconds
        : player.current.seconds;
    final progress = total == 0 ? 0.0 : player.remaining / total;

    return SizedBox(
      width: 168,
      height: 168,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 10,
            strokeCap: StrokeCap.round,
            color: preparing ? AppColors.outline : AppColors.accent,
            backgroundColor: AppColors.divider,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                preparing
                    ? '${player.remaining}'
                    : formatClock(player.remaining),
                key: const Key('routine_timer'),
                style: const TextStyle(
                  fontSize: 46,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  fontFeatures: tabularFigures,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                player.paused ? '일시정지' : (preparing ? '준비' : '남은 시간'),
                style: const TextStyle(fontSize: 14, color: AppColors.subText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      child: Text(label),
    );
  }
}
