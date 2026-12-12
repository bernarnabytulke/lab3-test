/// Затримка однієї операції асинхронного сховища за замовчуванням.
const Duration defaultLatency = Duration(milliseconds: 300);

/// Інтервал між елементами потоку `watchAll` за замовчуванням.
const Duration defaultStreamInterval = Duration(milliseconds: 100);

/// Вартість, починаючи з якої показання вважається «дорогим».
const double defaultAlertThreshold = 1000;

/// Скільки сповіщень про дорогі показання пропускає конвеєр.
const int defaultAlertLimit = 2;
