import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/validators.dart';

void main() {
  group('isValidOtp', () {
    test('accepts exactly six digits', () {
      expect(isValidOtp('481203'), isTrue);
      expect(isValidOtp('000000'), isTrue);
    });
    test('rejects codes that are too short or too long', () {
      expect(isValidOtp('48120'), isFalse);
      expect(isValidOtp('4812030'), isFalse);
      expect(isValidOtp(''), isFalse);
    });
    test('rejects letters, spaces and non-ASCII digits', () {
      expect(isValidOtp('48120a'), isFalse);
      expect(isValidOtp('481 20'), isFalse);
      expect(isValidOtp('٤٨١٢٠٣'), isFalse);
    });
  });
}