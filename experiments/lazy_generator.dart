// Експеримент: лінивість генератора async*.
Stream<int> numbers() async* {
  print('  [генератор] тіло почало виконуватися');
  for (var i = 1; i <= 3; i++) {
    yield i;
  }
}

Future<void> main() async {
  final stream = numbers();
  print('Потік створено, ніхто не підписаний.');
  await Future<void>.delayed(const Duration(milliseconds: 300));
  print('Минуло 300 мс; тіло генератора досі не виконувалося. Підписуємось:');
  await for (final n in stream) {
    print('  отримано $n');
  }
}
