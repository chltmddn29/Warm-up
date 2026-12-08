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

  Motion? get _motion => exerciseMotions[widget.exerciseId];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(restart: false);
  }

  @override
  void didUpdateWidget(ExerciseFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(restart: oldWidget.exerciseId != widget.exerciseId);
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
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: FigurePainter(
            view: motion.view,
            pose: motion.poseAt(_controller.value),
            wallX: motion.wallX,
          ),
        ),
      ),
    );
  }
}

/// [Pose]를 그리는 캐릭터. 둥근 머리에 머리띠를 두른 초록 몸.
class FigurePainter extends CustomPainter {
  FigurePainter({required this.view, required this.pose, this.wallX});

  final FigureView view;
  final Pose pose;
  final double? wallX;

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

  static const near = AppColors.accent;
  static final far = Color.lerp(AppColors.accent, Colors.white, 0.45)!;
  static const headband = Color(0xFFE8892B);

  /// 각도(도)의 방향. 0은 아래, 90은 오른쪽, 180은 위.
  static Offset dir(double deg) {
    final r = deg * math.pi / 180;
    return Offset(math.sin(r), math.cos(r));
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
      canvas.drawRRect(
        RRect.fromLTRBR(
          wall,
          10,
          wall + 5,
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

    // 앞모습은 어깨·골반 폭을 넓히고, 옆모습은 겹치지 않을 만큼만 벌린다.
    final shoulderHalf = front ? 9.0 * (1 - 0.55 * p.twist.abs()) : 1.5;
    final hipHalf = front ? 5.0 : 1.5;
    final twistShift = side * (front ? 3.0 * p.twist : 0);

    final neck = pelvis + up * _torsoLen + twistShift;
    final shoulderMid = pelvis + up * (_torsoLen - _shoulderDrop) + twistShift;
    final lShoulder = shoulderMid - side * shoulderHalf;
    final rShoulder = shoulderMid + side * shoulderHalf;
    final lHip = pelvis - const Offset(1, 0) * hipHalf;
    final rHip = pelvis + const Offset(1, 0) * hipHalf;
    final head = neck + dir(180 - p.lean - p.head) * (_neck + _headR);
    final footLen = front ? 4.0 : 7.0;

    final farPaint = _limb(front ? near : far);
    final nearPaint = _limb(near);

    void arm(Offset shoulder, double upper, double fore, Paint paint) {
      final elbow = shoulder + dir(upper) * _upperArm;
      final hand = elbow + dir(upper + fore) * _foreArm;
      canvas.drawPath(
        Path()
          ..moveTo(shoulder.dx, shoulder.dy)
          ..lineTo(elbow.dx, elbow.dy)
          ..lineTo(hand.dx, hand.dy),
        paint,
      );
    }

    void leg(Offset hip, double thigh, double shin, double foot, Paint paint) {
      final knee = hip + dir(thigh) * _thigh;
      final ankle = knee + dir(thigh + shin) * _shin;
      final toe = ankle + dir(foot) * footLen;
      canvas.drawPath(
        Path()
          ..moveTo(hip.dx, hip.dy)
          ..lineTo(knee.dx, knee.dy)
          ..lineTo(ankle.dx, ankle.dy)
          ..lineTo(toe.dx, toe.dy),
        paint,
      );
    }

    final torsoPaint = Paint()
      ..color = near
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;

    if (front) {
      leg(lHip, p.lThigh, p.lShin, p.lFoot, nearPaint);
      leg(rHip, p.rThigh, p.rShin, p.rFoot, nearPaint);
      canvas.drawLine(pelvis, shoulderMid, torsoPaint);
      _paintHead(canvas, head, p.lean + p.head, front: true);
      arm(lShoulder, p.lArm, p.lFore, nearPaint);
      arm(rShoulder, p.rArm, p.rFore, nearPaint);
    } else {
      arm(lShoulder, p.lArm, p.lFore, farPaint);
      leg(lHip, p.lThigh, p.lShin, p.lFoot, farPaint);
      leg(rHip, p.rThigh, p.rShin, p.rFoot, nearPaint);
      canvas.drawLine(pelvis, shoulderMid, torsoPaint);
      _paintHead(canvas, head, p.lean + p.head, front: false);
      arm(rShoulder, p.rArm, p.rFore, nearPaint);
    }
  }

  Paint _limb(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5.5
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// 머리, 머리띠, 눈. [tilt]만큼 기울여 그린다.
  void _paintHead(
    Canvas canvas,
    Offset center,
    double tilt, {
    required bool front,
  }) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(tilt * math.pi / 180);
    canvas.drawCircle(Offset.zero, _headR, Paint()..color = near);
    canvas.drawLine(
      const Offset(-_headR + 0.6, -3.4),
      const Offset(_headR - 0.6, -3.4),
      Paint()
        ..color = headband
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.butt,
    );
    final eye = Paint()..color = Colors.white;
    if (front) {
      canvas
        ..drawCircle(const Offset(-3, 0.5), 1.3, eye)
        ..drawCircle(const Offset(3, 0.5), 1.3, eye);
    } else {
      canvas.drawCircle(const Offset(4.2, 0.2), 1.3, eye);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FigurePainter old) =>
      old.pose != pose || old.view != view || old.wallX != wallX;
}
