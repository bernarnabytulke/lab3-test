import 'constants.dart';
import 'entity.dart';

/// Помилка: сутність із заданим ідентифікатором не знайдено.
class NotFoundException implements Exception {
  /// Створює помилку для ідентифікатора [id].
  const NotFoundException(this.id);

  /// Ідентифікатор, якого немає в сховищі.
  final String id;

  @override
  String toString() => 'NotFoundException: сутність "$id" не знайдено';
}

/// Асинхронне сховище сутностей. Затримки імітують доступ до джерела даних.
class AsyncRepository<T extends Entity> {
  /// Створює сховище; [initial] завантажується одразу, без затримок.
  AsyncRepository({
    this.latency = defaultLatency,
    this.streamInterval = defaultStreamInterval,
    Iterable<T> initial = const [],
  }) : _items = {for (final item in initial) item.id: item};

  /// Затримка однієї операції.
  final Duration latency;

  /// Інтервал між елементами потоку [watchAll].
  final Duration streamInterval;

  final Map<String, T> _items;

  /// Миттєвий знімок кількості елементів (без затримки).
  int get length => _items.length;

  /// Повертає сутність за [id] або `null`.
  Future<T?> load(String id) async {
    await Future<void>.delayed(latency);
    return _items[id];
  }

  /// Повертає сутність за [id]; кидає [NotFoundException], якщо її немає.
  Future<T> loadRequired(String id) async {
    final item = await load(id);
    if (item == null) {
      throw NotFoundException(id);
    }
    return item;
  }

  /// Зберігає сутність.
  Future<void> save(T item) async {
    await Future<void>.delayed(latency);
    _items[item.id] = item;
  }

  /// Видаляє сутність; повертає `true`, якщо вона існувала.
  Future<bool> delete(String id) async {
    await Future<void>.delayed(latency);
    return _items.remove(id) != null;
  }

  /// Видає сутності по одній у міру «надходження».
  Stream<T> watchAll() async* {
    for (final item in _items.values.toList()) {
      await Future<void>.delayed(streamInterval);
      yield item;
    }
  }
}
