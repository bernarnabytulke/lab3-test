import 'reading.dart';

/// Метод розширення на `Iterable<Reading>`.
extension ReadingStats on Iterable<Reading> {
  /// Загальна вартість (fold).
  double get totalCost => fold(0.0, (sum, r) => sum + r.cost);

  /// Повертає кілька значень одним записом (record).
  ({double total, double average, Reading? max}) summarize() {
    final list = toList();
    if (list.isEmpty) {
      return (total: 0.0, average: 0.0, max: null);
    }
    final total = list.totalCost;
    final max = list.fold<Reading?>(
      null,
      (m, r) => m == null || r.cost > m.cost ? r : m,
    );
    return (total: total, average: total / list.length, max: max);
  }
}
