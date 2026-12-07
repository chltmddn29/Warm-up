import 'package:dio/dio.dart';

import '../models/routine.dart';
import '../models/session.dart';

/// 워밍업 서버 API. 명세: 노션 "API 명세서", 요약은 docs/AGENTS.md.
class WarmupApi {
  WarmupApi(this._dio);

  final Dio _dio;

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
    );
    return res.data!['id'] as int;
  }

  /// 이 기기의 완료 기록 (최근 순).
  Future<List<SessionRecord>> getSessions() async {
    final res = await _dio.get<Map<String, dynamic>>('/sessions');
    return [
      for (final s in res.data!['sessions'] as List)
        SessionRecord.fromJson(s as Map<String, dynamic>),
    ];
  }
}
