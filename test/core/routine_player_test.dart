import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/core/models/routine.dart';
import 'package:warm_up/features/routine/routine_providers.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();
  final steps = [
    for (final s in data.steps.take(2)) s.step.copyWith(seconds: 5),
  ];
  final routine = Routine(totalSeconds: 10, steps: steps, notices: const []);

  /// 루틴을 불러온 상태의 컨테이너와 플레이어 구독을 만든다.
  ProviderContainer createContainer(FakeAsync async) {
    final container = ProviderContainer(
      overrides: [
        routineProvider.overrideWith(
          (ref) async => RoutineResult(routine: routine, isOffline: false),
        ),
      ],
    );
    container.listen(routineProvider, (_, _) {});
    async.flushMicrotasks();
    container.listen(routinePlayerProvider, (_, _) {});
    return container;
  }

  test('0초가 되면 3초 준비 후 다음 동작, 마지막이 끝나면 완료', () {
    fakeAsync((async) {
      final c = createContainer(async);
      PlayerState s() => c.read(routinePlayerProvider);

      expect(s().index, 0);
      expect(s().remaining, 5);

      async.elapse(const Duration(seconds: 5));
      expect(s().index, 1);
      expect(s().phase, PlayerPhase.prepare);
      expect(s().remaining, 3);

      async.elapse(const Duration(seconds: 3));
      expect(s().phase, PlayerPhase.exercise);
      expect(s().remaining, 5);

      async.elapse(const Duration(seconds: 5));
      expect(s().isFinished, isTrue);
      expect(s().elapsedSeconds, 13);
      c.dispose();
    });
  });

  test('일시정지 중에는 시간이 흐르지 않는다', () {
    fakeAsync((async) {
      final c = createContainer(async);
      final player = c.read(routinePlayerProvider.notifier);

      async.elapse(const Duration(seconds: 2));
      player.togglePause();
      async.elapse(const Duration(seconds: 10));
      expect(c.read(routinePlayerProvider).remaining, 3);
      expect(c.read(routinePlayerProvider).paused, isTrue);

      player.togglePause();
      async.elapse(const Duration(seconds: 1));
      expect(c.read(routinePlayerProvider).remaining, 2);
      c.dispose();
    });
  });

  test('이전·다음은 동작의 처음부터 시작하고, 마지막에서 다음은 완료', () {
    fakeAsync((async) {
      final c = createContainer(async);
      final player = c.read(routinePlayerProvider.notifier);

      player.previous();
      expect(c.read(routinePlayerProvider).index, 0);

      async.elapse(const Duration(seconds: 2));
      player.next();
      expect(c.read(routinePlayerProvider).index, 1);
      expect(c.read(routinePlayerProvider).remaining, 5);

      player.previous();
      expect(c.read(routinePlayerProvider).index, 0);
      expect(c.read(routinePlayerProvider).remaining, 5);

      player
        ..next()
        ..next();
      expect(c.read(routinePlayerProvider).isFinished, isTrue);
      c.dispose();
    });
  });
}
