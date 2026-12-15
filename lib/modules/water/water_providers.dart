import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import 'data/water_dao.dart';

final waterDaoProvider = Provider<WaterDao>((ref) {
  return WaterDao(ref.watch(appDatabaseProvider));
});

final todayWaterSnapshotProvider = StreamProvider<TodayWaterSnapshot>((ref) {
  final day = ref.watch(todayDateProvider);
  return ref.watch(waterDaoProvider).watchDaySnapshot(day);
});
