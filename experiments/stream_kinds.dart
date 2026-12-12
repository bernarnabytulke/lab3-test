// Експерименти: помилка всередині потоку; одноразова й широкомовна підписка.
import 'dart:async';

Stream<int> sourceWithError() {
  final controller = StreamController<int>()
    ..add(1)
    ..addError(StateError('збій у потоці'))
    ..add(3);
  controller.close();
  return controller.stream;
}

Future<void> main() async {
  print('--- await for: помилка перериває цикл ---');
  try {
    await for (final v in sourceWithError()) {
      print('  await for: $v');
    }
  } catch (e) {
    print('  await for перервано: $e');
  }

  print('--- listen з cancelOnError: false ---');
  final done = Completer<void>();
  final subscription = sourceWithError().listen(
    (v) => print('  listen: $v'),
    onError: (Object e) => print('  listen: помилка $e, потік триває'),
    onDone: done.complete,
    cancelOnError: false,
  );
  await done.future;
  await subscription.cancel();

  print('--- одноразова підписка: другий listen ---');
  final single = StreamController<int>();
  final first = single.stream.listen((_) {});
  try {
    single.stream.listen((_) {});
  } on StateError catch (e) {
    print('  StateError: ${e.message}');
  }
  await first.cancel();

  print('--- широкомовний потік ---');
  final broadcast = StreamController<int>.broadcast();
  broadcast.add(1); // слухачів ще немає: подію буде втрачено
  final received = <int>[];
  final s1 = broadcast.stream.listen(received.add);
  final s2 = broadcast.stream.listen(received.add);
  broadcast.add(2);
  await Future<void>.delayed(Duration.zero);
  print('  два підписники прийняли: $received (подія 1 втрачена)');
  await s1.cancel();
  await s2.cancel();
  await broadcast.close();
}
