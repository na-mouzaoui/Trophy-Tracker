/// Formatage français léger (sans dépendance externe).
String formatIntFr(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}

String formatDecimalFr(num value, {int digits = 1}) {
  return value.toStringAsFixed(digits).replaceAll('.', ',');
}

String formatPercentFr(double percent) {
  if (percent > 0 && percent < 1) return '< 1 %';
  return '${percent.round()} %';
}

const _monthsFr = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

String formatDateFr(DateTime date) {
  return '${date.day} ${_monthsFr[date.month - 1]} ${date.year}';
}
