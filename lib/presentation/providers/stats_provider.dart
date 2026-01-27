import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'data_provider.dart';

part 'stats_provider.g.dart';

@riverpod
double averageMood(Ref ref, String userId) {
  final entriesAsync = ref.watch(emotionEntriesProvider(userId));
  return entriesAsync.when(
    data: (list) {
      if (list.isEmpty) return 5.0;
      return list.map((e) => e.moodLevel).reduce((a, b) => a + b) / list.length;
    },
    loading: () => 5.0,
    error: (_, __) => 5.0,
  );
}

@riverpod
double averageSleep(Ref ref, String userId) {
  final entriesAsync = ref.watch(healthEntriesProvider(userId));
  return entriesAsync.when(
    data: (list) {
      if (list.isEmpty) return 7.0;
      return list.map((e) => e.sleepHours).reduce((a, b) => a + b) / list.length;
    },
    loading: () => 7.0,
    error: (_, __) => 7.0,
  );
}

@riverpod
double averageStress(Ref ref, String userId) {
  final entriesAsync = ref.watch(stressEntriesProvider(userId));
  return entriesAsync.when(
    data: (list) {
      if (list.isEmpty) return 5.0;
      return list.map((e) => e.level).reduce((a, b) => a + b) / list.length;
    },
    loading: () => 5.0,
    error: (_, __) => 5.0,
  );
}

@riverpod
double totalSpentThisMonth(Ref ref, String userId) {
  final entriesAsync = ref.watch(financeEntriesProvider(userId));
  return entriesAsync.when(
    data: (list) {
      final now = DateTime.now();
      final thisMonth = list.where((entry) =>
          entry.date.year == now.year && entry.date.month == now.month);
      
      if (thisMonth.isEmpty) return 0.0;
      return thisMonth
          .map((e) => e.totalSpent)
          .reduce((a, b) => a + b);
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
}
