// Експеримент: глобальна змінна в Isolate.run.
import 'dart:isolate';

int globalCounter = 0;

Future<void> main() async {
  final inside = await Isolate.run(() {
    globalCounter += 10;
    return globalCounter;
  });
  print('Усередині ізолята globalCounter = $inside');
  print('У головному ізоляті globalCounter = $globalCounter');
}
