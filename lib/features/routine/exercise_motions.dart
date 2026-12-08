import 'exercise_figure.dart';

/// 동작 ID별 캐릭터 움직임. `exercises.json`의 모든 동작 ID가 여기에 있어야 한다.
///
/// 외부 자료를 따라 그리지 않고, 동작 설명을 보고 직접 만든 자세다.
/// 각도 규칙은 [Pose] 참고.
const exerciseMotions = <String, Motion>{
  // 제자리 가볍게 뛰기: 팔다리를 번갈아 흔들며 통통 뛴다.
  'jog': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 800),
    frames: [
      Pose(
        y: 57,
        lean: 6,
        lArm: 35,
        lFore: 75,
        rArm: -40,
        rFore: 80,
        lThigh: -20,
        lShin: -38,
        lFoot: 60,
        rThigh: 35,
        rShin: -45,
      ),
      Pose(
        y: 59,
        lean: 4,
        lArm: 0,
        lFore: 70,
        rArm: 0,
        rFore: 70,
        lThigh: 5,
        lShin: -20,
        rThigh: -5,
        rShin: -20,
      ),
      Pose(
        y: 57,
        lean: 6,
        lArm: -40,
        lFore: 80,
        rArm: 35,
        rFore: 75,
        lThigh: 35,
        lShin: -45,
        rThigh: -20,
        rShin: -38,
        rFoot: 60,
      ),
      Pose(
        y: 59,
        lean: 4,
        lArm: 0,
        lFore: 70,
        rArm: 0,
        rFore: 70,
        lThigh: -5,
        lShin: -20,
        rThigh: 5,
        rShin: -20,
      ),
    ],
  ),

  // 손목·발목 돌리기: 깍지 낀 손목과 앞쪽 발목을 원을 그리듯 돌린다.
  'wrist_ankle_circle': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 2000),
    frames: [
      Pose(
        lArm: 30,
        lFore: 70,
        rArm: 30,
        rFore: 70,
        rThigh: 12,
        rShin: -8,
        rFoot: 35,
      ),
      Pose(
        lArm: 38,
        lFore: 55,
        rArm: 38,
        rFore: 55,
        rThigh: 12,
        rShin: -8,
        rFoot: 55,
      ),
      Pose(
        lArm: 44,
        lFore: 70,
        rArm: 44,
        rFore: 70,
        rThigh: 12,
        rShin: -8,
        rFoot: 75,
      ),
      Pose(
        lArm: 38,
        lFore: 85,
        rArm: 38,
        rFore: 85,
        rThigh: 12,
        rShin: -8,
        rFoot: 55,
      ),
    ],
  ),

  // 목 기울이기·돌리기: 고개를 좌우로 천천히 기울인다.
  'neck_tilt_turn': Motion(
    view: FigureView.front,
    period: Duration(milliseconds: 4000),
    frames: [
      Pose.front(),
      Pose.front(head: -24),
      Pose.front(),
      Pose.front(head: 24),
    ],
  ),

  // 어깨 돌리기: 손끝을 어깨에 올리고 팔꿈치로 큰 원을 그린다.
  'shoulder_roll': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 2400),
    loop: false,
    frames: [
      Pose(lArm: -25, lFore: 165, rArm: 0, rFore: 165),
      Pose(lArm: 65, lFore: 165, rArm: 90, rFore: 165),
      Pose(lArm: 155, lFore: 165, rArm: 180, rFore: 165),
      Pose(lArm: 245, lFore: 165, rArm: 270, rFore: 165),
      Pose(lArm: 335, lFore: 165, rArm: 360, rFore: 165),
    ],
  ),

  // 허리 돌리기: 손을 허리에 두고 골반으로 원을 그린다.
  'waist_circle': Motion(
    view: FigureView.front,
    period: Duration(milliseconds: 3200),
    frames: [
      Pose.front(
        x: 46,
        lean: 7,
        lArm: -40,
        lFore: 110,
        rArm: 40,
        rFore: -110,
        lThigh: 3,
        rThigh: 9,
      ),
      Pose.front(y: 57.5, lArm: -40, lFore: 110, rArm: 40, rFore: -110),
      Pose.front(
        x: 54,
        lean: -7,
        lArm: -40,
        lFore: 110,
        rArm: 40,
        rFore: -110,
        lThigh: -9,
        rThigh: -3,
      ),
      Pose.front(y: 60, lArm: -40, lFore: 110, rArm: 40, rFore: -110),
    ],
  ),

  // 다리 앞뒤 흔들기: 벽을 짚고 바깥쪽 다리를 흔든다.
  'leg_swing': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 1600),
    wallX: 80,
    frames: [
      Pose(
        lean: -3,
        lArm: 80,
        lFore: 0,
        rArm: -10,
        rFore: 15,
        rThigh: 45,
        rShin: -10,
        rFoot: 100,
      ),
      Pose(
        lean: 5,
        lArm: 80,
        lFore: 0,
        rArm: -10,
        rFore: 15,
        rThigh: -30,
        rShin: -10,
        rFoot: 70,
      ),
    ],
  ),

  // 앉았다 일어나기: 엉덩이를 뒤로 빼며 앉았다가 일어난다.
  'squat': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 3000),
    frames: [
      Pose(x: 50, lArm: 10, lFore: 10, rArm: 10, rFore: 10),
      Pose(
        x: 34,
        y: 70.5,
        lean: 40,
        head: -25,
        lArm: 88,
        lFore: 0,
        rArm: 92,
        rFore: 0,
        lThigh: 65,
        lShin: -70,
        rThigh: 65,
        rShin: -70,
      ),
    ],
  ),

  // 뒤꿈치 들기: 발끝으로 섰다가 내려온다.
  'heel_raise': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 2200),
    frames: [Pose(), Pose(y: 54, lFoot: 45, rFoot: 45)],
  ),

  // 발목 당기고 밀기: 앞에 둔 발의 뒤꿈치를 대고 발끝을 당겼다 민다.
  'ankle_pull_push': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 1800),
    frames: [
      Pose(
        x: 47,
        y: 60,
        lean: -3,
        lThigh: -3,
        lShin: -8,
        rThigh: 22,
        rShin: 4,
        rFoot: 140,
      ),
      Pose(
        x: 47,
        y: 60,
        lean: -3,
        lThigh: -3,
        lShin: -8,
        rThigh: 22,
        rShin: 4,
        rFoot: 55,
      ),
    ],
  ),

  // 한 발로 서기: 무릎을 살짝 굽혀 한 발로 버틴다.
  'single_leg_balance': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 3000),
    frames: [
      Pose(
        y: 60,
        lean: -3,
        lArm: 20,
        lFore: 20,
        rArm: 25,
        rFore: 20,
        lThigh: 6,
        lShin: -12,
        rThigh: 52,
        rShin: -95,
        rFoot: 70,
      ),
      Pose(
        x: 50.5,
        y: 60,
        lean: 3,
        lArm: 25,
        lFore: 20,
        rArm: 20,
        rFore: 20,
        lThigh: 6,
        lShin: -12,
        rThigh: 58,
        rShin: -95,
        rFoot: 70,
      ),
    ],
  ),

  // 무릎 모아 돌리기: 손을 무릎에 얹고 작은 원을 그린다.
  'knee_circle': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 2400),
    frames: [
      Pose(
        x: 49,
        y: 61.5,
        lean: 50,
        head: -30,
        lArm: -22,
        lFore: 0,
        rArm: -18,
        rFore: 0,
        lThigh: 20,
        lShin: -40,
        rThigh: 20,
        rShin: -40,
      ),
      Pose(
        x: 47.5,
        y: 62,
        lean: 50,
        head: -30,
        lArm: -20,
        lFore: 0,
        rArm: -16,
        rFore: 0,
        lThigh: 28,
        lShin: -46,
        rThigh: 28,
        rShin: -46,
      ),
      Pose(
        x: 47,
        y: 63,
        lean: 50,
        head: -30,
        lArm: -22,
        lFore: 0,
        rArm: -18,
        rFore: 0,
        lThigh: 30,
        lShin: -52,
        rThigh: 30,
        rShin: -52,
      ),
      Pose(
        x: 48,
        y: 62.5,
        lean: 50,
        head: -30,
        lArm: -24,
        lFore: 0,
        rArm: -20,
        rFore: 0,
        lThigh: 24,
        lShin: -48,
        rThigh: 24,
        rShin: -48,
      ),
    ],
  ),

  // 제자리 무릎 들며 걷기: 무릎을 골반 높이까지 번갈아 든다.
  'knee_lift_march': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 2000),
    frames: [
      Pose(
        lArm: 25,
        lFore: 40,
        rArm: -20,
        rFore: 30,
        rThigh: 80,
        rShin: -90,
        rFoot: 85,
      ),
      Pose(),
      Pose(
        lArm: -20,
        lFore: 30,
        rArm: 25,
        rFore: 40,
        lThigh: 80,
        lShin: -90,
        lFoot: 85,
      ),
      Pose(),
    ],
  ),

  // 허벅지 앞 늘리기: 벽을 짚고 같은 쪽 손으로 발등을 잡아 당긴다.
  'quad_stretch': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 3000),
    wallX: 80,
    frames: [
      Pose(
        lean: 2,
        lArm: 80,
        lFore: 0,
        rArm: -22,
        rFore: 5,
        rThigh: -12,
        rShin: -150,
        rFoot: -80,
      ),
      Pose(
        lean: 4,
        lArm: 80,
        lFore: 0,
        rArm: -24,
        rFore: 5,
        rThigh: -14,
        rShin: -156,
        rFoot: -80,
      ),
    ],
  ),

  // 허벅지 뒤 늘리기: 앞발 뒤꿈치를 대고 엉덩이를 빼며 상체를 숙인다.
  'hamstring_reach': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 3200),
    frames: [
      Pose(
        x: 45,
        y: 62,
        lean: 28,
        head: -15,
        lArm: 15,
        lFore: 0,
        rArm: 18,
        rFore: 0,
        lThigh: -5,
        lShin: -30,
        rThigh: 25,
        rFoot: 140,
      ),
      Pose(
        x: 44,
        y: 62.5,
        lean: 42,
        head: -18,
        lArm: 20,
        lFore: 0,
        rArm: 24,
        rFore: 0,
        lThigh: -5,
        lShin: -32,
        rThigh: 25,
        rFoot: 140,
      ),
    ],
  ),

  // 종아리 늘리기: 벽을 짚고 뒷다리 뒤꿈치를 붙인 채 앞무릎을 굽힌다.
  'calf_stretch': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 3000),
    wallX: 92,
    frames: [
      Pose(
        x: 55,
        y: 62.5,
        lean: 22,
        lArm: 63,
        lFore: 40,
        rArm: 67,
        rFore: 40,
        lThigh: -27,
        lFoot: 80,
        rThigh: 30,
        rShin: -35,
      ),
      Pose(
        x: 56.5,
        y: 63,
        lean: 25,
        lArm: 63,
        lFore: 38,
        rArm: 67,
        rFore: 38,
        lThigh: -28,
        lFoot: 80,
        rThigh: 33,
        rShin: -40,
      ),
    ],
  ),

  // 발끝·뒤꿈치 걷기: 발끝으로, 그다음 뒤꿈치로 걷는다.
  'toe_heel_walk': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 2400),
    frames: [
      Pose(
        y: 55.5,
        lArm: 15,
        lFore: 10,
        rArm: -15,
        rFore: 10,
        lThigh: -10,
        lShin: -5,
        lFoot: 55,
        rThigh: 12,
        rFoot: 55,
      ),
      Pose(
        y: 55.5,
        lArm: -15,
        lFore: 10,
        rArm: 15,
        rFore: 10,
        lThigh: 12,
        lFoot: 55,
        rThigh: -10,
        rShin: -5,
        rFoot: 55,
      ),
      Pose(
        y: 57.5,
        lArm: 15,
        lFore: 10,
        rArm: -15,
        rFore: 10,
        lThigh: -10,
        lFoot: 135,
        rThigh: 12,
        rFoot: 135,
      ),
      Pose(
        y: 57.5,
        lArm: -15,
        lFore: 10,
        rArm: 15,
        rFore: 10,
        lThigh: 12,
        lFoot: 135,
        rThigh: -10,
        rFoot: 135,
      ),
    ],
  ),

  // 옆구리 늘리기: 한 팔을 머리 위로 올려 반대쪽으로 기울인다.
  'side_reach': Motion(
    view: FigureView.front,
    period: Duration(milliseconds: 4800),
    frames: [
      Pose.front(),
      Pose.front(
        x: 53,
        lean: -18,
        lArm: -40,
        lFore: 110,
        rArm: 200,
        rFore: 10,
        lThigh: -7,
        rThigh: -1.5,
      ),
      Pose.front(),
      Pose.front(
        x: 47,
        lean: 18,
        lArm: -200,
        lFore: -10,
        rArm: 40,
        rFore: -110,
        lThigh: 1.5,
        rThigh: 7,
      ),
    ],
  ),

  // 선 채로 상체 비틀기: 팔을 가슴 앞에 모으고 상체만 좌우로 돌린다.
  'standing_twist': Motion(
    view: FigureView.front,
    period: Duration(milliseconds: 3200),
    frames: [
      Pose.front(lArm: -25, lFore: 125, rArm: 25, rFore: -125),
      Pose.front(
        twist: 1,
        head: 4,
        lArm: -25,
        lFore: 125,
        rArm: 25,
        rFore: -125,
      ),
      Pose.front(lArm: -25, lFore: 125, rArm: 25, rFore: -125),
      Pose.front(
        twist: -1,
        head: -4,
        lArm: -25,
        lFore: 125,
        rArm: 25,
        rFore: -125,
      ),
    ],
  ),

  // 팔 가로질러 당기기: 한 팔을 가슴 앞으로 뻗고 반대 팔로 감싸 당긴다.
  'cross_arm_pull': Motion(
    view: FigureView.front,
    period: Duration(milliseconds: 3000),
    frames: [
      Pose.front(lArm: -20, lFore: 159, rArm: -80, rFore: 0),
      Pose.front(lArm: -24, lFore: 162, rArm: -86, rFore: 0),
    ],
  ),

  // 팔 크게 돌리기: 팔을 쭉 펴고 큰 원을 그린다.
  'arm_circle': Motion(
    view: FigureView.side,
    period: Duration(milliseconds: 2400),
    loop: false,
    frames: [
      Pose(lArm: -30, lFore: 0, rArm: 0, rFore: 0),
      Pose(lArm: 60, lFore: 0, rArm: 90, rFore: 0),
      Pose(lArm: 150, lFore: 0, rArm: 180, rFore: 0),
      Pose(lArm: 240, lFore: 0, rArm: 270, rFore: 0),
      Pose(lArm: 330, lFore: 0, rArm: 360, rFore: 0),
    ],
  ),
};
