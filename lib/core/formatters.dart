// Shared formatting helpers. Screens call these; they never format by hand.

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// 124050 -> "1,240.50". Takes whole minor units (cents).
String formatAmount(int minorUnits) {
  final negative = minorUnits < 0;
  final absolute = minorUnits.abs();
  final whole = _groupThousands((absolute ~/ 100).toString());
  final cents = (absolute % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}$whole.$cents';
}

String _groupThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// (8, 2029) -> "08/29".
String formatExpiry(int month, int year) =>
    '${month.toString().padLeft(2, '0')}/${(year % 100).toString().padLeft(2, '0')}';

/// "4417" -> "•••• •••• •••• 4417". Only the last four digits are ever shown.
String maskedCardNumber(String last4) => '•••• •••• •••• $last4';

String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 18) return 'Good afternoon';
  return 'Good evening';
}

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "Today, 08:12", "Yesterday, 17:40" or "12 Dec, 09:05".
String formatActivityTime(DateTime when, DateTime now) {
  final time = _hhmm(when);
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(when.year, when.month, when.day);
  final daysAgo = today.difference(day).inDays;
  if (daysAgo == 0) return 'Today, $time';
  if (daysAgo == 1) return 'Yesterday, $time';
  return '${when.day} ${_months[when.month - 1]}, $time';
}

/// "Updated just now", "Updated 5 min ago" or "Updated 08:12".
String formatUpdated(DateTime updatedAt, DateTime now) {
  final minutes = now.difference(updatedAt).inMinutes;
  if (minutes < 1) return 'Updated just now';
  if (minutes < 60) return 'Updated $minutes min ago';
  return 'Updated ${_hhmm(updatedAt)}';
}

/// "4000001234564417" -> "4000 0012 3456 4417".
String formatCardNumber(String digits) {
  final clean = digits.replaceAll(RegExp(r'\D'), '');
  final buffer = StringBuffer();
  for (var i = 0; i < clean.length; i++) {
    if (i > 0 && i % 4 == 0) buffer.write(' ');
    buffer.write(clean[i]);
  }
  return buffer.toString();
}

/// 42 -> "0:42", 75 -> "1:15".
String formatCountdown(int seconds) {
  final minutes = seconds ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}