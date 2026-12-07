import 'package:go_router/go_router.dart';

import 'features/complete/complete_screen.dart';
import 'features/condition/condition_screen.dart';
import 'features/history/history_screen.dart';
import 'features/home/home_screen.dart';
import 'features/routine/routine_screen.dart';

GoRouter createRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(path: '/condition', builder: (_, _) => const ConditionScreen()),
    GoRoute(path: '/routine', builder: (_, _) => const RoutineScreen()),
    GoRoute(path: '/complete', builder: (_, _) => const CompleteScreen()),
    GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
  ],
);
