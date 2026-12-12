/// Тип комунальної послуги. Перелічення з полями, конструктором і методом.
enum ServiceType {
  electricity('Електроенергія', 'кВт·год', 250),
  water('Вода', 'м³', 15),
  gas('Газ', 'м³', 120),
  heating('Опалення', 'Гкал', 8);

  const ServiceType(this.title, this.unit, this.monthlyNorm);

  /// Назва послуги, як вона записана у вхідних даних.
  final String title;

  /// Одиниця виміру.
  final String unit;

  /// Місячна норма споживання.
  final double monthlyNorm;

  /// Форматує значення з одиницею виміру.
  String format(double value) => '${value.toStringAsFixed(1)} $unit';

  /// Шукає послугу за назвою; `null`, якщо такої немає.
  static ServiceType? fromTitle(String title) =>
      ServiceType.values.where((s) => s.title == title).firstOrNull;
}
