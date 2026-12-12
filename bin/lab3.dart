import 'dart:async';
import 'dart:isolate';

import 'package:lab3/lab3.dart';

/// Затримка однієї демонстраційної операції.
const Duration demoDelay = Duration(milliseconds: 500);

/// Верхня межа пошуку простих чисел.
const int primesLimit = 2000000;

/// Період допоміжного таймера, що показує «живість» головного ізолята.
const Duration tickInterval = Duration(milliseconds: 50);

/// Кількість елементів, які читаємо з потоку в демонстрації.
const int watchCount = 5;

Future<void> main() async {
  final readings = parseValidReadings(sampleLines);
  print('Коректних показань: ${readings.length}');

  await _compareSequentialAndConcurrent(readings);
  await _compareErrorHandling(readings);
  await _watchAll(readings);
  await _feedDemo(readings);
  await _isolateDemo();
}

Future<void> _compareSequentialAndConcurrent(List<Reading> readings) async {
  print('\n--- Послідовно й одночасно (3 операції по 500 мс) ---');
  final repo = AsyncRepository<Reading>(latency: demoDelay, initial: readings);
  final ids = readings.take(3).map((r) => r.id).toList();

  final sequential = Stopwatch()..start();
  for (final id in ids) {
    await repo.load(id);
  }
  sequential.stop();

  final concurrent = Stopwatch()..start();
  await Future.wait(ids.map(repo.load));
  concurrent.stop();

  print('Послідовні await: ${sequential.elapsedMilliseconds} мс');
  print('Future.wait:      ${concurrent.elapsedMilliseconds} мс');
}

Future<void> _compareErrorHandling(List<Reading> readings) async {
  print('\n--- Помилка в одній із трьох операцій ---');
  final repo = AsyncRepository<Reading>(
    latency: const Duration(milliseconds: 100),
    initial: readings,
  );
  final ids = [readings[0].id, 'missing', readings[1].id];
  List<Future<Reading>> calls() => ids.map(repo.loadRequired).toList();

  try {
    await Future.wait(calls());
  } on NotFoundException catch (e) {
    print('Future.wait: одна помилка, результатів немає: $e');
  }

  try {
    await calls().wait;
  } on ParallelWaitError<List<Reading?>, List<AsyncError?>> catch (e) {
    print('.wait: ParallelWaitError, доступно по кожній операції:');
    for (var i = 0; i < ids.length; i++) {
      print('  [$i] значення: ${e.values[i]?.id}, помилка: ${e.errors[i]?.error}');
    }
  }
}

Future<void> _watchAll(List<Reading> readings) async {
  print('\n--- Потік async* та await for ---');
  final repo = AsyncRepository<Reading>(initial: readings);
  await for (final r in repo.watchAll().take(watchCount)) {
    print('  отримано ${r.id}');
  }
}

Future<void> _feedDemo(List<Reading> readings) async {
  print('\n--- StreamController: події до підписки ---');
  final feed = ReadingFeed();
  for (final r in readings.take(3)) {
    feed.publish(r);
  }
  final received = <String>[];
  final subscription = feed.stream.listen((r) => received.add(r.id));
  await Future<void>.delayed(Duration.zero);
  print('Отримано після підписки: ${received.length} події');
  await subscription.cancel();
  print('Підписку скасовано явно.');

  print('\n--- Конвеєр where → map → take ---');
  final pipeFeed = ReadingFeed();
  final alerts = <String>[];
  final alertSub = highCostAlerts(pipeFeed.stream).listen(alerts.add);
  readings.forEach(pipeFeed.publish);
  await Future<void>.delayed(Duration.zero);
  await alertSub.cancel();
  alerts.forEach(print);
}

Future<void> _isolateDemo() async {
  print('\n--- Ізолят: важке обчислення (прості числа до $primesLimit) ---');

  var ticks = 0;
  final timer = Timer.periodic(tickInterval, (_) => ticks++);
  final onMain = Stopwatch()..start();
  final countMain = countPrimes(primesLimit);
  onMain.stop();
  final ticksMain = ticks;

  ticks = 0;
  final inIsolate = Stopwatch()..start();
  final countIsolate = await Isolate.run(() => countPrimes(primesLimit));
  inIsolate.stop();
  final ticksIsolate = ticks;
  timer.cancel();

  print('У головному ізоляті: ${onMain.elapsedMilliseconds} мс '
      '(результат $countMain), тіків таймера за час обчислення: $ticksMain');
  print('В Isolate.run:       ${inIsolate.elapsedMilliseconds} мс '
      '(результат $countIsolate), тіків таймера за час обчислення: '
      '$ticksIsolate');

  final twoOnMain = Stopwatch()..start();
  countPrimes(primesLimit);
  countPrimes(primesLimit);
  twoOnMain.stop();

  final twoInIsolates = Stopwatch()..start();
  await Future.wait([
    Isolate.run(() => countPrimes(primesLimit)),
    Isolate.run(() => countPrimes(primesLimit)),
  ]);
  twoInIsolates.stop();
  print('Два обчислення послідовно в головному: '
      '${twoOnMain.elapsedMilliseconds} мс');
  print('Два обчислення в двох ізолятах:        '
      '${twoInIsolates.elapsedMilliseconds} мс');
}
