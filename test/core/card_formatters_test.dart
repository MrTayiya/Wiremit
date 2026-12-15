import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/formatters.dart';

void main() {
  group('formatCardNumber', () {
    test('groups digits in fours', () {
      expect(formatCardNumber('4000001234564417'), '4000 0012 3456 4417');
    });
    test('ignores spaces already present', () {
      expect(formatCardNumber('4000 0012 3456 4417'), '4000 0012 3456 4417');
    });
    test('handles an empty string', () => expect(formatCardNumber(''), ''));
  });

  group('formatCountdown', () {
    test('pads seconds', () => expect(formatCountdown(5), '0:05'));
    test('shows seconds under a minute', () => expect(formatCountdown(42), '0:42'));
    test('rolls over to minutes', () => expect(formatCountdown(75), '1:15'));
    test('zero', () => expect(formatCountdown(0), '0:00'));
  });
}