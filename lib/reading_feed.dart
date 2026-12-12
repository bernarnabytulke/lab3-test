import 'dart:async';

import 'constants.dart';
import 'reading.dart';

/// Джерело подій предметної області: нові показання лічильників.
///
/// Потік одноразової підписки: події, додані до підписки, буферизуються.
class ReadingFeed {
  final StreamController<Reading> _controller = StreamController<Reading>();

  /// Потік подій.
  Stream<Reading> get stream => _controller.stream;

  /// Публікує нове показання.
  void publish(Reading reading) => _controller.add(reading);

  /// Закриває джерело.
  Future<void> close() => _controller.close();
}

/// Конвеєр: залишає дорогі показання, формує текст, бере перші [limit].
Stream<String> highCostAlerts(
  Stream<Reading> source, {
  double threshold = defaultAlertThreshold,
  int limit = defaultAlertLimit,
}) => source
    .where((r) => r.cost > threshold)
    .map((r) => '${r.id}: ${r.cost.toStringAsFixed(2)} грн')
    .take(limit);
