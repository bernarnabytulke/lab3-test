import 'entity.dart';

/// Сховище сутностей. Обмеження `T extends Entity` гарантує наявність
/// члена `id`, тож сховище може індексувати елементи, нічого не знаючи про T.
class Repository<T extends Entity> {
  final Map<String, T> _items = {};

  int get length => _items.length;

  Iterable<T> get all => _items.values;

  void add(T item) => _items[item.id] = item;

  T? findById(String id) => _items[id];

  Iterable<T> where(bool Function(T) test) => _items.values.where(test);

  /// Групує елементи за ключем, який обчислює [key].
  Map<K, List<T>> groupBy<K>(K Function(T) key) {
    final result = <K, List<T>>{};
    for (final item in _items.values) {
      result.putIfAbsent(key(item), () => []).add(item);
    }
    return result;
  }
}
