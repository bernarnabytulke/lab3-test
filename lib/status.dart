/// Статус показання. Запечатана ієрархія з трьома підтипами.
sealed class ReadingStatus {
  const ReadingStatus();

  /// Поліморфний метод: кожен підтип описує себе сам.
  String describe();
}

final class Idle extends ReadingStatus {
  const Idle();

  @override
  String describe() => 'Споживання відсутнє';
}

final class Normal extends ReadingStatus {
  const Normal(this.amount);

  final double amount;

  @override
  String describe() => 'У межах норми (${amount.toStringAsFixed(1)})';
}

final class High extends ReadingStatus {
  const High(this.amount, this.excess);

  final double amount;
  final double excess;

  @override
  String describe() => 'Перевищення норми на ${excess.toStringAsFixed(1)}';
}

/// Коефіцієнт штрафу за статусом. Switch-вираз без default: компілятор
/// перевіряє його на вичерпність.
double penaltyRate(ReadingStatus status) => switch (status) {
  Idle() => 0.0,
  Normal() => 0.0,
  High(:final excess) => excess * 0.1,
};
