// Експеримент: забутий await. Папка experiments виключена з аналізу.
import 'package:lab3/lab3.dart';

Future<void> main() async {
  const meter = Meter('EL-100231', ServiceType.electricity);

  final noAwait = AsyncRepository<Meter>(
    latency: const Duration(milliseconds: 200),
  );
  noAwait.save(meter); // забули await
  print('Без await: одразу після save у сховищі ${noAwait.length} елемент(ів)');
  await Future<void>.delayed(const Duration(milliseconds: 300));
  print('Без await: через 300 мс у сховищі ${noAwait.length} елемент(ів)');

  final withAwait = AsyncRepository<Meter>(
    latency: const Duration(milliseconds: 200),
  );
  await withAwait.save(meter);
  print('З await: одразу після save у сховищі ${withAwait.length} елемент(ів)');
}
