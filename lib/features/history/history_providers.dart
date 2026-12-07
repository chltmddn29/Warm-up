import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/session.dart';
import '../../core/providers.dart';

/// 지난 워밍업 기록 (F-09). 실패하면 화면에서 다시 시도한다.
final historyProvider = FutureProvider.autoDispose<List<SessionRecord>>(
  retry: (_, _) => null,
  (ref) => ref.read(apiProvider).getSessions(),
);
