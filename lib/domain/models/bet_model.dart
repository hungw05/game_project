class BetModel {
  static const List<int> chipValues = [10000, 20000, 50000, 100000, 200000, 500000];

  static String formatChip(int value) {
    if (value >= 1000) {
      return '${value ~/ 1000}K';
    }
    return value.toString();
  }

  static String formatMoney(int value) {
    final str = value.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write(',');
      }
    }
    return buffer.toString().split('').reversed.join();
  }
}
