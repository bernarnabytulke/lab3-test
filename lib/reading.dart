import 'date_extension.dart';
import 'entity.dart';
import 'service_type.dart';
import 'status.dart';

/// Розібрані поля рядка.
typedef Fields = ({
  DateTime date,
  ServiceType service,
  double previous,
  double current,
  double tariff,
  String meter,
});

/// Результат розбору: або поля, або опис помилки.
typedef FieldsResult = ({Fields? fields, String? error});

/// Розбирає рядок CSV без винятків (tryParse).
FieldsResult parseFields(String line) {
  final parts = line.split(';').map((p) => p.trim()).toList();
  if (parts.length != 6) {
    return (
      fields: null,
      error: 'Очікувалось 6 полів, знайдено ${parts.length}',
    );
  }
  final date = DateTime.tryParse(parts[0]);
  if (date == null) {
    return (fields: null, error: 'Некоректна дата "${parts[0]}"');
  }
  final service = ServiceType.fromTitle(parts[1]);
  if (service == null) {
    return (fields: null, error: 'Невідомий тип послуги "${parts[1]}"');
  }
  final previous = double.tryParse(parts[2]);
  if (previous == null) {
    return (fields: null, error: 'Попереднє "${parts[2]}" не є числом');
  }
  final current = double.tryParse(parts[3]);
  if (current == null) {
    return (fields: null, error: 'Поточне "${parts[3]}" не є числом');
  }
  final tariff = double.tryParse(parts[4]);
  if (tariff == null) {
    return (fields: null, error: 'Тариф "${parts[4]}" не є числом');
  }
  return (
    fields: (
      date: date,
      service: service,
      previous: previous,
      current: current,
      tariff: tariff,
      meter: parts[5],
    ),
    error: null,
  );
}

Fields _fieldsOrThrow(String line) {
  final result = parseFields(line);
  final fields = result.fields;
  if (fields == null) {
    throw FormatException(result.error ?? 'Невідома помилка', line);
  }
  return fields;
}

/// Показання лічильника. Клас незмінний: усі поля final.
///
/// Конструктор не константний, бо DateTime не має константних конструкторів.
class Reading extends Entity with Auditable {
  Reading({
    required this.date,
    required this.service,
    required this.previous,
    required this.current,
    required this.tariff,
    required this.meter,
  });

  /// Іменований конструктор: замінює функцію parseLine з лабораторної 1.
  /// Кидає [FormatException] для некоректного рядка.
  Reading.fromCsv(String line) : this._fromFields(_fieldsOrThrow(line));

  Reading._fromFields(Fields f)
    : date = f.date,
      service = f.service,
      previous = f.previous,
      current = f.current,
      tariff = f.tariff,
      meter = f.meter;

  /// Фабричний конструктор: повертає вже створений екземпляр для того
  /// самого рядка (кешування).
  factory Reading.cached(String line) =>
      _cache.putIfAbsent(line, () => Reading.fromCsv(line));

  static final Map<String, Reading> _cache = {};

  /// Розбір без винятків: запис із результатом і описом помилки.
  static ({Reading? reading, String? error}) tryParse(String line) {
    final result = parseFields(line);
    final fields = result.fields;
    if (fields == null) {
      return (reading: null, error: result.error);
    }
    return (reading: Reading._fromFields(fields), error: null);
  }

  static final RegExp meterPattern = RegExp(
    r'^(?<kind>[A-Z]{2})-(?<number>\d{6})$',
  );

  final DateTime date;
  final ServiceType service;
  final double previous;
  final double current;
  final double tariff;
  final String meter;

  @override
  String get id => '$meter@${date.isoDate}';

  /// Спожито за період.
  double get consumption => current - previous;

  /// Вартість = спожито × тариф.
  double get cost => consumption * tariff;

  /// Статус за нормою; switch з охоронцями `when`.
  ReadingStatus get status {
    final c = consumption;
    return switch (c) {
      final v when v <= 0 => const Idle(),
      final v when v > service.monthlyNorm => High(v, v - service.monthlyNorm),
      final v => Normal(v),
    };
  }

  /// Перевіряє діапазони й повертає перелік порушень.
  List<String> validate({DateTime? now}) {
    final today = now ?? DateTime.now();
    return [
      if (!meterPattern.hasMatch(meter))
        'Номер лічильника "$meter" не відповідає формату',
      if (date.year < 2000 || date.isAfter(today))
        'Дата ${date.isoDate} поза допустимим діапазоном',
      if (previous < 0) 'Попереднє значення $previous від’ємне',
      if (current < previous)
        'Поточне ($current) менше за попереднє ($previous)',
      if (tariff <= 0) 'Тариф $tariff має бути додатним',
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is Reading &&
      date == other.date &&
      service == other.service &&
      previous == other.previous &&
      current == other.current &&
      tariff == other.tariff &&
      meter == other.meter;

  @override
  int get hashCode =>
      Object.hash(date, service, previous, current, tariff, meter);

  @override
  String toString() =>
      'Reading(${date.isoDate}, ${service.title}, '
      '$previous -> $current, x$tariff, $meter)';
}
