/// Рахує прості числа від 2 до [limit] перебором дільників.
///
/// Свідомо повільна синхронна функція: приклад важкого обчислення.
int countPrimes(int limit) {
  var count = 0;
  for (var n = 2; n <= limit; n++) {
    if (_isPrime(n)) {
      count++;
    }
  }
  return count;
}

bool _isPrime(int n) {
  for (var d = 2; d * d <= n; d++) {
    if (n % d == 0) {
      return false;
    }
  }
  return true;
}
