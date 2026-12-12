# Лабораторна робота 3. Асинхронна та паралельна обробка даних (Dart)

Варіант 11: показання лічильників. Проєкт розвиває модель лабораторної роботи 2
(`lib/` містить її класи без змін) асинхронним шаром, потоками подій і
ізолятом. Джерело даних імітується затримками (`Future.delayed`).

## Запуск

```
dart pub get
dart analyze
dart format .
dart test
dart run bin/lab3.dart
```

## Структура

| Файл | Зміст |
|------|-------|
| `lib/async_repository.dart` | `AsyncRepository<T extends Entity>`: `load`, `loadRequired`, `save`, `delete`, `watchAll` (`async*`), `NotFoundException` |
| `lib/reading_feed.dart` | `ReadingFeed` на `StreamController`, конвеєр `highCostAlerts` (`where → map → take`) |
| `lib/heavy.dart` | `countPrimes` — важке синхронне обчислення для `Isolate.run` |
| `lib/constants.dart` | іменовані константи (затримки, поріг, ліміт) |
| `lib/sample_data.dart` | вхідні рядки та `parseValidReadings` |
| `lib/*.dart` (решта) | модель із лабораторної роботи 2 |
| `bin/lab3.dart` | демонстрація всіх можливостей |
| `test/async_test.dart` | модульні тести (`package:test`) |
| `experiments/` | експерименти з методички, виключені з `dart analyze` |

## Ключові рішення

- **Лінти `unawaited_futures` і `discarded_futures`** увімкнено в
  `analysis_options.yaml`: забутий `await` підсвічується аналізатором.
  Експеримент із забутим `await` винесено в `experiments/` і запускається
  окремо.
- **Затримки як параметри конструктора.** `AsyncRepository` приймає `latency`
  і `streamInterval`, тому тести працюють із `Duration.zero` і не чекають.
- **`loadRequired`** кидає `NotFoundException`; завдяки цьому в демонстрації
  можна змусити одну з трьох одночасних операцій завершитися помилкою.
- **Потік подій — `StreamController` одноразової підписки.** Події, додані до
  підписки, буферизуються й не втрачаються. Широкомовний потік такої
  буферизації не має (див. експеримент).
- **Явне скасування підписок.** Результат `listen()` зберігається в змінній і
  скасовується через `cancel()`.
- **Ізолят лише для важкого обчислення.** `countPrimes` — чиста функція від
  `int`, тому в `Isolate.run` передається лише число.

## Залежності з pub.dev

| Пакет | Навіщо | Альтернатива |
|-------|--------|--------------|
| `test` (dev) | модульні тести, `group`, `setUp`, `expectLater`, матчери потоків | `expect` без фреймворку — немає групування, матчерів потоків і запуску `dart test` |
| `lints` (dev) | набір правил `recommended` для `dart analyze` | `very_good_analysis` — суворіший, але надмірний для цієї роботи |

## Оператор `!`, `late`, `dynamic`

У `lib/`, `bin/` і `test/` оператор `!`, ключове слово `late` і тип `dynamic`
не використовуються. У тестах стан `setUp` зберігається в змінній, яку
ініціалізовано при оголошенні, тому `late` не потрібен.

## Результати перевірок

(Вставити з GitHub Actions: `dart analyze`, `dart fix --dry-run`,
`dart format`, `dart test`, вивід програми та експериментів.)
