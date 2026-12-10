import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warm_up/features/routine/exercise_figure.dart';
import 'package:warm_up/features/routine/exercise_motions.dart';

import '../helpers.dart';

void main() {
  final data = loadTestExerciseData();

  test('모든 동작에 캐릭터 움직임이 있다', () {
    final ids = data.steps.map((s) => s.step.id).toSet();
    expect(exerciseMotions.keys.toSet(), ids);
  });

  test('한 방향으로 도는 동작은 끝 자세가 첫 자세와 겉모습이 같다', () {
    for (final MapEntry(:key, :value) in exerciseMotions.entries) {
      if (value.loop) continue;
      final first = value.frames.first;
      final last = value.frames.last;
      expect((last.lArm - first.lArm) % 360, 0, reason: key);
      expect((last.rArm - first.rArm) % 360, 0, reason: key);
      expect(last.lFore, first.lFore, reason: key);
      expect(last.rFore, first.rFore, reason: key);
    }
  });

  test('반복 주기의 시작과 끝은 같은 자세다', () {
    final motion = exerciseMotions['squat']!;
    final start = motion.poseAt(0);
    final end = motion.poseAt(1);
    expect(end.y, closeTo(start.y, 1e-9));
    expect(motion.poseAt(0.5).y, closeTo(motion.frames[1].y, 1e-9));
  });

  testWidgets('멈춤 상태면 움직이지 않고, 재생하면 움직인다', (tester) async {
    Widget figure({required bool playing}) => MaterialApp(
      home: SizedBox(
        width: 140,
        height: 190,
        child: ExerciseFigure(
          exerciseId: 'squat',
          label: '앉았다 일어나기 자세',
          playing: playing,
        ),
      ),
    );
    Pose currentPose() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(ExerciseFigure),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as FigurePainter)
            .pose;

    await tester.pumpWidget(figure(playing: false));
    final still = currentPose().y;
    await tester.pump(const Duration(milliseconds: 700));
    expect(currentPose().y, still);

    await tester.pumpWidget(figure(playing: true));
    await tester.pump(const Duration(milliseconds: 700));
    expect(currentPose().y, isNot(still));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('좌우로 밀면 캐릭터가 돌고, 두 번 누르면 처음 방향으로 돌아온다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 140,
            height: 190,
            child: ExerciseFigure(
              exerciseId: 'squat',
              label: '앉았다 일어나기 자세',
              playing: false,
            ),
          ),
        ),
      ),
    );
    double yaw() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(ExerciseFigure),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as FigurePainter)
            .yaw;

    expect(yaw(), 0);
    await tester.drag(
      find.byKey(const Key('figure_rotate')),
      const Offset(90, 0),
    );
    await tester.pump();
    expect(yaw(), greaterThan(1.5));

    await tester.tap(find.byKey(const Key('figure_rotate')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('figure_rotate')));
    await tester.pumpAndSettle();
    expect(yaw(), 0);
  });
}
