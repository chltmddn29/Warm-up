import 'package:dio/dio.dart';

import '../models/routine.dart';
import '../models/session.dart';

/// 워밍업 서버 API. 명세: 노션 "API 명세서", 요약은 docs/AGENTS.md.
class WarmupApi {
  WarmupApi(this._dio);

  final Dio _dio;

  /// 무료 서버는 잠들어 있으면 깨어나는 데 30초~1분 걸린다.
  /// 기록 저장·조회는 기다려도 되는 요청이라 이 시간만큼 기다린다.
  /// 루틴은 기다리지 않고 기본 타임아웃 뒤 내장 루틴으로 진행한다.
  static const _wakeTimeout = Duration(seconds: 70);
  static final _slow = Options(
    sendTimeout: _wakeTimeout,
    receiveTimeout: _wakeTimeout,
  );

  /// 잠든 서버를 미리 깨운다. 결과는 쓰지 않고 실패해도 무시한다.
  Future<void> wake() async {
    try {
      await _dio.get<void>('/health', options: _slow);
    } catch (_) {}
  }

  Future<Routine> getRoutine({
    required List<String> stiff,
    required List<String> pain,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/routines',
      queryParameters: {
        if (stiff.isNotEmpty) 'stiff': stiff.join(','),
        if (pain.isNotEmpty) 'pain': pain.join(','),
      },
    );
    return Routine.fromJson(res.data!);
  }

  /// 저장된 기록 id를 반환한다.
  Future<int> postSession(SessionRequest request) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/sessions',
      data: request.toJson(),
      options: _slow,
    );
    return res.data!['id'] as int;
  }

  /// 이 기기의 완료 기록 (최근 순).
  Future<List<SessionRecord>> getSessions() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/sessions',
      options: _slow,
    );
    return [
      for (final s in res.data!['sessions'] as List)
        SessionRecord.fromJson(s as Map<String, dynamic>),
    ];
  }
}
