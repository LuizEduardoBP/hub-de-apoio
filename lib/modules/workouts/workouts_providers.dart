import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import 'data/workouts_dao.dart';

final workoutsDaoProvider = Provider<WorkoutsDao>((ref) {
  return WorkoutsDao(ref.watch(appDatabaseProvider));
});

final todayWorkoutsSnapshotProvider = StreamProvider<TodayWorkoutsSnapshot>((
  ref,
) {
  final day = ref.watch(todayDateProvider);
  return ref.watch(workoutsDaoProvider).watchSnapshot(day);
});
