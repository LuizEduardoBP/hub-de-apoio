import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import 'data/medications_dao.dart';

final medicationsDaoProvider = Provider<MedicationsDao>((ref) {
  return MedicationsDao(ref.watch(appDatabaseProvider));
});

final medicationsWithSchedulesProvider =
    StreamProvider<List<MedicationWithSchedules>>((ref) {
      return ref
          .watch(medicationsDaoProvider)
          .watchActiveMedicationsWithSchedules();
    });

final todayMedicationsSnapshotProvider =
    StreamProvider<TodayMedicationsSnapshot>((ref) {
      final day = ref.watch(todayDateProvider);
      return ref.watch(medicationsDaoProvider).watchDaySnapshot(day);
    });
