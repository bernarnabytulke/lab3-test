import 'dart:async';

import 'package:lab3/lab3.dart';
import 'package:test/test.dart';

Reading _reading(String meter, int day, {double current = 10}) => Reading(
  date: DateTime(2024, 1, day),
  service: ServiceType.water,
  previous: 0,
  current: current,
  tariff: 10,
  meter: meter,
);

AsyncRepository<Reading> _newRepo() => AsyncRepository<Reading>(
  latency: Duration.zero,
  streamInterval: Duration.zero,
);

void main() {
  group('AsyncRepository', () {
    var repo = _newRepo();
    final first = _reading('WT-000001', 1);
    final second = _reading('WT-000001', 2);

    setUp(() {
      repo = _newRepo();
    });

    test('save then load returns the same reading', () async {
      await repo.save(first);
      expect(await repo.load(first.id), equals(first));
    });

    test('load of a missing id returns null', () async {
      expect(await repo.load('nope'), isNull);
    });

    test('loadRequired throws NotFoundException for a missing id', () async {
      await expectLater(
        repo.loadRequired('nope'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('delete removes the reading and reports whether it existed', () async {
      await repo.save(first);
      expect(await repo.delete(first.id), isTrue);
      expect(await repo.delete(first.id), isFalse);
      expect(await repo.load(first.id), isNull);
    });

    test('watchAll emits readings in insertion order', () async {
      await repo.save(first);
      await repo.save(second);
      await expectLater(
        repo.watchAll().map((r) => r.id),
        emitsInOrder([first.id, second.id, emitsDone]),
      );
    });

    test('.wait reports ParallelWaitError when one call fails', () async {
      await repo.save(first);
      final calls = [repo.loadRequired(first.id), repo.loadRequired('nope')];
      await expectLater(
        calls.wait,
        throwsA(isA<ParallelWaitError<List<Reading?>, List<AsyncError?>>>()),
      );
    });
  });

  group('ReadingFeed', () {
    test('events published before subscription arrive in order', () async {
      final feed = ReadingFeed();
      final a = _reading('WT-000001', 1);
      final b = _reading('WT-000001', 2);
      final c = _reading('WT-000001', 3);
      feed
        ..publish(a)
        ..publish(b)
        ..publish(c);
      final expectation = expectLater(
        feed.stream,
        emitsInOrder([a, b, c, emitsDone]),
      );
      await feed.close();
      await expectation;
    });

    test('highCostAlerts filters cheap readings and takes the first two', () async {
      final feed = ReadingFeed();
      final cheap = _reading('WT-000001', 1, current: 1);
      final dear1 = _reading('WT-000001', 2, current: 500);
      final dear2 = _reading('WT-000001', 3, current: 600);
      final dear3 = _reading('WT-000001', 4, current: 700);
      final expectation = expectLater(
        highCostAlerts(feed.stream),
        emitsInOrder([
          contains(dear1.id),
          contains(dear2.id),
          emitsDone,
        ]),
      );
      for (final r in [cheap, dear1, dear2, dear3]) {
        feed.publish(r);
      }
      await expectation;
      unawaited(feed.close());
    });

    test('an error in the middle of a stream does not drop later events', () async {
      final controller = StreamController<int>()
        ..add(1)
        ..addError(StateError('збій'))
        ..add(3);
      unawaited(controller.close());
      await expectLater(
        controller.stream,
        emitsInOrder([1, emitsError(isA<StateError>()), 3, emitsDone]),
      );
    });
  });

  group('countPrimes', () {
    test('counts primes up to 30', () {
      expect(countPrimes(30), equals(10));
    });
  });
}
