// Експеримент: try/catch навколо виклику без await не ловить помилку.
Future<void> failing() async {
  await Future<void>.delayed(const Duration(milliseconds: 100));
  throw StateError('збій в асинхронній функції');
}

Future<void> main() async {
  try {
    failing(); // без await
    print('Виклик failing() повернувся, блок catch не спрацював.');
  } catch (e) {
    print('Спіймано: $e');
  }
  await Future<void>.delayed(const Duration(milliseconds: 300));
  print('main завершився нормально.');
}
