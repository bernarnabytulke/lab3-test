/// Метод розширення на вбудований тип DateTime.
extension IsoDate on DateTime {
  /// Дата у форматі рррр-мм-дд.
  String get isoDate => toIso8601String().substring(0, 10);

  /// Кількість повних днів між цією датою та [other].
  int daysSince(DateTime other) => difference(other).inDays;
}
