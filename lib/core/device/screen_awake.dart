import 'package:wakelock_plus/wakelock_plus.dart';

/// 루틴 진행 중 화면 꺼짐 방지. 테스트에서는 가짜로 override한다.
class ScreenAwake {
  const ScreenAwake();

  Future<void> enable() => WakelockPlus.enable();

  Future<void> disable() => WakelockPlus.disable();
}
