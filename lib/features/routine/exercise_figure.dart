import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'exercise_motions.dart';

/// 캐릭터를 보는 방향. 옆모습은 오른쪽(+x)을 본다.
enum FigureView { side, front }

/// 캐릭터의 한 순간 자세.
///
/// 각도는 도 단위이고, 0은 아래, 90은 오른쪽(옆모습에서는 앞), 180은 위다.
/// - 팔(`lArm`, `rArm`)·허벅지(`lThigh`, `rThigh`)·발(`lFoot`, `rFoot`)은 화면 기준 각도
/// - 팔꿈치(`lFore`, `rFore`)·무릎(`lShin`, `rShin`)은 윗마디에서 더 꺾는 각도
/// - `lean`은 상체가 오른쪽(앞)으로 기운 정도, `head`는 상체 기준 고개 기울기
/// - `twist`는 앞모습에서 상체를 돌린 정도(-1~1)
///
/// `l`은 화면 왼쪽 또는 옆모습의 먼 쪽, `r`은 화면 오른쪽 또는 가까운 쪽이다.
/// 좌표는 가로 100, 세로 104 공간에서 골반 위치(`x`, `y`)이고 바닥은 y=100이다.
class Pose {
  const Pose({
    this.x = 50,
    this.y = 59,
    this.lean = 0,
    this.head = 0,
    this.twist = 0,
    this.lArm = -4,
    this.lFore = 8,
    this.rArm = 4,
    this.rFore = 8,
    this.lThigh = 0,
    this.lShin = 0,
    this.lFoot = 90,
    this.rThigh = 0,
    this.rShin = 0,
    this.rFoot = 90,
  });

  /// 앞모습 기본값: 팔은 몸 옆으로 살짝 벌리고, 발끝은 바깥을 본다.
  const Pose.front({
    this.x = 50,
    this.y = 59,
    this.lean = 0,
    this.head = 0,
    this.twist = 0,
    this.lArm = -12,
    this.lFore = -4,
    this.rArm = 12,
    this.rFore = 4,
    this.lThigh = -3,
    this.lShin = 0,
    this.lFoot = -90,
    this.rThigh = 3,
    this.rShin = 0,
    this.rFoot = 90,
  });

  final double x;
  final double y;
  final double lean;
  final double head;
  final double twist;
  final double lArm;
  final double lFore;
  final double rArm;
  final double rFore;
  final double lThigh;
  final double lShin;
  final double lFoot;
  final double rThigh;
  final double rShin;
  final double rFoot;

  static Pose lerp(Pose a, Pose b, double t) {
    double l(double p, double q) => p + (q - p) * t;
    return Pose(
      x: l(a.x, b.x),
      y: l(a.y, b.y),
      lean: l(a.lean, b.lean),
      head: l(a.head, b.head),
      twist: l(a.twist, b.twist),
      lArm: l(a.lArm, b.lArm),
      lFore: l(a.lFore, b.lFore),
      rArm: l(a.rArm, b.rArm),
      rFore: l(a.rFore, b.rFore),
      lThigh: l(a.lThigh, b.lThigh),
      lShin: l(a.lShin, b.lShin),
      lFoot: l(a.lFoot, b.lFoot),
      rThigh: l(a.rThigh, b.rThigh),
      rShin: l(a.rShin, b.rShin),
      rFoot: l(a.rFoot, b.rFoot),
    );
  }
}

/// 한 동작의 반복 움직임.
///
/// [loop]가 true면 마지막 자세에서 첫 자세로 돌아오며 반복한다.
/// 팔 돌리기처럼 한 방향으로 계속 도는 동작은 false로 두고,
/// 첫 자세와 겉모습이 같은 자세(각도 +360)를 마지막에 직접 넣는다.
class Motion {
  const Motion({
    required this.view,
    required this.period,
    required this.frames,
    this.wallX,
    this.loop = true,
  });

  final FigureView view;
  final Duration period;
  final List<Pose> frames;

  /// 벽을 짚는 동작이면 벽 왼쪽 면의 x 좌표.
  final double? wallX;
  final bool loop;

  /// 반복 주기의 [t](0~1) 지점 자세.
  Pose poseAt(double t) {
    final seq = loop ? [...frames, frames.first] : frames;
    if (seq.length == 1) return seq.first;
    final segments = seq.length - 1;
    final pos = t.clamp(0.0, 1.0) * segments;
    final i = math.min(pos.floor(), segments - 1);
    final local = Curves.easeInOut.transform(pos - i);
    return Pose.lerp(seq[i], seq[i + 1], local);
  }
}

/// 루틴 진행 화면의 운동 자세 캐릭터. 동작마다 직접 만든 움직임을 반복한다.
/// 좌우로 밀면 세로축을 중심으로 360도 돌려 볼 수 있고, 두 번 누르면 처음 방향으로 돌아온다.
class ExerciseFigure extends StatefulWidget {
  const ExerciseFigure({
    super.key,
    required this.exerciseId,
    required this.label,
    required this.playing,
  });

  final String exerciseId;

  /// 화면 읽기 프로그램용 설명.
  final String label;

  /// false면 첫 자세에서 멈춘다 (일시정지, 준비 카운트).
  final bool playing;

  @override
  State<ExerciseFigure> createState() => _ExerciseFigureState();
}

class _ExerciseFigureState extends State<ExerciseFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  /// 캐릭터를 돌린 각도 (라디안). 동작이 바뀌면 처음 방향으로 돌아온다.
  double _yaw = 0;

  /// 손가락을 1px 밀 때 도는 각도. 화면 폭의 절반쯤 밀면 한 바퀴 돈다.
  static const _yawPerPixel = 0.035;

  Motion? get _motion => exerciseMotions[widget.exerciseId];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(restart: false);
  }

  @override
  void didUpdateWidget(ExerciseFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = oldWidget.exerciseId != widget.exerciseId;
    if (changed) _yaw = 0;
    _sync(restart: changed);
  }

  void _sync({required bool restart}) {
    final motion = _motion;
    if (motion == null) {
      _controller.stop();
      return;
    }
    _controller.duration = motion.period;
    if (restart) _controller.value = 0;
    // 기기에서 애니메이션 줄이기를 켰으면 움직이지 않는다.
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.playing && !reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      if (reduceMotion) _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = _motion;
    if (motion == null) return const SizedBox.shrink();
    return Semantics(
      label: widget.label,
      image: true,
      child: GestureDetector(
        key: const Key('figure_rotate'),
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) =>
            setState(() => _yaw += d.delta.dx * _yawPerPixel),
        onDoubleTap: () => setState(() => _yaw = 0),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  size: Size.infinite,
                  painter: FigurePainter(
                    view: motion.view,
                    pose: motion.poseAt(_controller.value),
                    wallX: motion.wallX,
                    yaw: _yaw,
                  ),
                ),
              ),
            ),
            const Positioned(
              right: 0,
              top: 0,
              child: ExcludeSemantics(
                child: Text(
                  '↔ 밀어서 돌려 보기',
                  style: TextStyle(fontSize: 11, color: AppColors.subText),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [Pose]를 그리는 캐릭터. 둥근 머리에 머리띠를 두른 초록 몸.
///
/// 자세는 평면(옆모습 또는 앞모습)에서 정의하고, 왼쪽·오른쪽 팔다리에 깊이(z)를 줘서
/// [yaw]만큼 세로축(x=50)을 중심으로 돌린 모습을 그린다. z는 화면 쪽(보는 사람 쪽)이 +다.
class FigurePainter extends CustomPainter {
  FigurePainter({
    required this.view,
    required this.pose,
    this.wallX,
    this.yaw = 0,
  });

  final FigureView view;
  final Pose pose;
  final double? wallX;

  /// 세로축으로 돌린 각도 (라디안). 0이면 [view] 그대로.
  final double yaw;

  static const _space = Size(100, 104);
  static const _groundY = 100.0;
  static const _torsoLen = 30.0;
  static const _shoulderDrop = 3.0;
  static const _upperArm = 15.0;
  static const _foreArm = 14.0;
  static const _thigh = 20.0;
  static const _shin = 20.0;
  static const _headR = 8.0;
  static const _neck = 5.0;
  static const _axisX = 50.0;

  static const near = AppColors.accent;
  static final far = Color.lerp(AppColors.accent, Colors.white, 0.45)!;
  static const headband = Color(0xFFE8892B);

  /// 각도(도)의 방향. 0은 아래, 90은 오른쪽, 180은 위.
  static Offset dir(double deg) {
    final r = deg * math.pi / 180;
    return Offset(math.sin(r), math.cos(r));
  }

  /// 평면 좌표 [p]와 깊이 [z]를 돌려서 화면 좌표와 깊이(클수록 앞)를 낸다.
  (Offset, double) _project(Offset p, double z) {
    final c = math.cos(yaw);
    final s = math.sin(yaw);
    final dx = p.dx - _axisX;
    return (Offset(_axisX + dx * c + z * s, p.dy), -dx * s + z * c);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / _space.width,
      size.height / _space.height,
    );
    canvas
      ..save()
      ..translate(
        (size.width - _space.width * scale) / 2,
        (size.height - _space.height * scale) / 2,
      )
      ..scale(scale);

    _paintScene(canvas);
    _paintBody(canvas);
    canvas.restore();
  }

  void _paintScene(Canvas canvas) {
    final ground = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(6, _groundY + 2),
      const Offset(94, _groundY + 2),
      ground,
    );
    final wall = wallX;
    if (wall != null) {
      // 벽은 두께 5, 폭 28인 판. 돌리면 화면에 보이는 폭이 바뀐다.
      final xs = [
        for (final x in [wall, wall + 5])
          for (final z in [-14.0, 14.0]) _project(Offset(x, 0), z).$1.dx,
      ];
      canvas.drawRRect(
        RRect.fromLTRBR(
          xs.reduce(math.min),
          10,
          xs.reduce(math.max),
          _groundY + 2,
          const Radius.circular(2),
        ),
        Paint()..color = AppColors.divider,
      );
    }
  }

  void _paintBody(Canvas canvas) {
    final front = view == FigureView.front;
    final p = pose;
    final pelvis = Offset(p.x, p.y);
    final up = dir(180 - p.lean);
    final side = dir(90 - p.lean);

    // 앞모습은 어깨·골반 폭을 평면에 두고, 옆모습은 좌우 폭을 깊이로 둔다.
    final shoulderHalf = front ? 9.0 * (1 - 0.55 * p.twist.abs()) : 1.5;
    final hipHalf = front ? 5.0 : 1.5;
    final twistShift = side * (front ? 3.0 * p.twist : 0);
    // 깊이: 옆모습은 먼 쪽(l)이 -, 가까운 쪽(r)이 +. 앞모습은 상체를 돌린 만큼만.
    final lShoulderZ = front ? 6.0 * p.twist : -6.0;
    final rShoulderZ = front ? -6.0 * p.twist : 6.0;
    final lHipZ = front ? 0.0 : -4.0;
    final rHipZ = front ? 0.0 : 4.0;
    // 앞모습의 발끝은 보는 사람 쪽을 향한다.
    final toeZ = front ? 5.0 : 0.0;

    final neck = pelvis + up * _torsoLen + twistShift;
    final shoulderMid = pelvis + up * (_torsoLen - _shoulderDrop) + twistShift;
    final lShoulder = shoulderMid - side * shoulderHalf;
    final rShoulder = shoulderMid + side * shoulderHalf;
    final lHip = pelvis - const Offset(1, 0) * hipHalf;
    final rHip = pelvis + const Offset(1, 0) * hipHalf;
    final head = neck + dir(180 - p.lean - p.head) * (_neck + _headR);
    final footLen = front ? 4.0 : 7.0;

    // 깊이 순으로 그릴 부위들. 같은 깊이면 다리 → 몸통 → 머리 → 팔 순서.
    final parts = <(double, void Function())>[];

    void limb(List<(Offset, double)> points, double bias) {
      final projected = [for (final (o, z) in points) _project(o, z)];
      final depth =
          projected.map((e) => e.$2).reduce((a, b) => a + b) / projected.length;
      final paint = _limb(depth < -1.5 ? far : near);
      final path = Path()..moveTo(projected.first.$1.dx, projected.first.$1.dy);
      for (final (o, _) in projected.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      parts.add((depth + bias, () => canvas.drawPath(path, paint)));
    }

    void arm(Offset shoulder, double z, double upper, double fore) {
      final elbow = shoulder + dir(upper) * _upperArm;
      final hand = elbow + dir(upper + fore) * _foreArm;
      limb([(shoulder, z), (elbow, z), (hand, z)], 0.3);
    }

    void leg(Offset hip, double z, double thigh, double shin, double foot) {
      final knee = hip + dir(thigh) * _thigh;
      final ankle = knee + dir(thigh + shin) * _shin;
      final toe = ankle + dir(foot) * footLen;
      limb([(hip, z), (knee, z), (ankle, z), (toe, z + toeZ)], -0.3);
    }

    leg(lHip, lHipZ, p.lThigh, p.lShin, p.lFoot);
    leg(rHip, rHipZ, p.rThigh, p.rShin, p.rFoot);
    arm(lShoulder, lShoulderZ, p.lArm, p.lFore);
    arm(rShoulder, rShoulderZ, p.rArm, p.rFore);

    final torsoPaint = Paint()
      ..color = near
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    parts
      ..add((
        0,
        () => canvas.drawLine(
          _project(pelvis, 0).$1,
          _project(shoulderMid, 0).$1,
          torsoPaint,
        ),
      ))
      ..add((
        0.1,
        () => _paintHead(
          canvas,
          _project(head, 0).$1,
          p.lean + p.head,
          front: front,
        ),
      ));

    parts.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, draw) in parts) {
      draw();
    }
  }

  Paint _limb(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5.5
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// 머리, 머리띠, 눈. 평면에서 [tilt]만큼 기운 머리를 [yaw]만큼 돌려 그린다.
  void _paintHead(
    Canvas canvas,
    Offset center,
    double tilt, {
    required bool front,
  }) {
    final c = math.cos(yaw);
    final s = math.sin(yaw);
    final t = tilt * math.pi / 180;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(math.atan2(math.sin(t) * c, math.cos(t)));
    canvas.drawCircle(Offset.zero, _headR, Paint()..color = near);
    canvas.drawLine(
      const Offset(-_headR + 0.6, -3.4),
      const Offset(_headR - 0.6, -3.4),
      Paint()
        ..color = headband
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.butt,
    );
    // 얼굴 방향(forward)과 옆 방향(lateral)을 (x, z)로 두고 눈 위치를 돌린다.
    final (fx, fz) = front ? (0.0, 1.0) : (1.0, 0.0);
    final (lx, lz) = front ? (1.0, 0.0) : (0.0, 1.0);
    final eye = Paint()..color = Colors.white;
    for (final sign in const [-1.0, 1.0]) {
      final x = fx * 4.2 + lx * 3 * sign;
      final z = fz * 4.2 + lz * 3 * sign;
      // 머리 뒤쪽에 있는 눈은 그리지 않는다.
      if (-x * s + z * c <= 0.5) continue;
      canvas.drawCircle(Offset(x * c + z * s, 0.4), 1.3, eye);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FigurePainter old) =>
      old.pose != pose ||
      old.view != view ||
      old.wallX != wallX ||
      old.yaw != yaw;
}
