import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/formatters.dart';

void main() {
  group('formatAmount', () {
    test('adds thousands separator and two decimals', () {
      expect(formatAmount(124050), '1,240.50');
    });
    test('pads single-digit cents', () => expect(formatAmount(10005), '100.05'));
    test('formats zero', () => expect(formatAmount(0), '0.00'));
    test('formats less than one unit', () => expect(formatAmount(5), '0.05'));
    test('groups millions', () => expect(formatAmount(123456789), '1,234,567.89'));
    test('keeps the sign of negative amounts', () {
      expect(formatAmount(-250), '-2.50');
    });
  });

  group('card helpers', () {
    test('formatExpiry pads month and shortens year', () {
      expect(formatExpiry(8, 2029), '08/29');
      expect(formatExpiry(12, 2030), '12/30');
    });
    test('maskedCardNumber shows only the last four digits', () {
      expect(maskedCardNumber('4417'), '•••• •••• •••• 4417');
    });
  });

  group('greetingFor', () {
    test('morning, afternoon and evening', () {
      expect(greetingFor(DateTime(2026, 12, 14, 5)), 'Good morning');
      expect(greetingFor(DateTime(2026, 12, 14, 12)), 'Good afternoon');
      expect(greetingFor(DateTime(2026, 12, 14, 18)), 'Good evening');
    });
  });

  group('formatActivityTime', () {
    final now = DateTime(2026, 12, 14, 20, 0);
    test('today', () {
      expect(formatActivityTime(DateTime(2026, 12, 14, 8, 12), now),
          'Today, 08:12');
    });
    test('yesterday', () {
      expect(formatActivityTime(DateTime(2026, 12, 13, 17, 40), now),
          'Yesterday, 17:40');
    });
    test('older dates show day and month', () {
      expect(formatActivityTime(DateTime(2026, 12, 2, 9, 5), now),
          '2 Dec, 09:05');
    });
  });

  group('formatUpdated', () {
    final now = DateTime(2026, 12, 14, 10, 0);
    test('just now', () {
      expect(formatUpdated(DateTime(2026, 12, 14, 9, 59, 30), now),
          'Updated just now');
    });
    test('minutes ago', () {
      expect(formatUpdated(DateTime(2026, 12, 14, 9, 55), now),
          'Updated 5 min ago');
    });
    test('an hour or more shows the time', () {
      expect(formatUpdated(DateTime(2026, 12, 14, 8, 12), now),
          'Updated 08:12');
    });
  });
}