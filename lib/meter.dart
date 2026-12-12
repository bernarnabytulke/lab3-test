import 'entity.dart';
import 'service_type.dart';

/// Лічильник: незмінна сутність з константним конструктором.
class Meter extends Entity with Auditable {
  const Meter(this.number, this.service);

  final String number;
  final ServiceType service;

  @override
  String get id => number;

  @override
  String toString() => 'Meter($number, ${service.title})';
}
