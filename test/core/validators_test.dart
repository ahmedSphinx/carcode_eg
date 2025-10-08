import 'package:flutter_test/flutter_test.dart';
import 'package:carcode_eg/core/utils/validators.dart';

void main() {
  group('VinValidators', () {
    group('normalize', () {
      test('should convert lowercase to uppercase', () {
        expect(VinValidators.normalize('abc123'), 'ABC123');
      });

      test('should normalize OCR confusions', () {
        expect(VinValidators.normalize('OIQ'), '010');
        expect(VinValidators.normalize('1OQ2'), '1002');
      });

      test('should handle mixed case and confusions', () {
        expect(VinValidators.normalize('AbC1oQ'), 'ABC100');
      });
    });

    group('isValidFormat', () {
      test('should accept valid VIN format', () {
        expect(VinValidators.isValidFormat('1HGCM82633A123456'), isTrue);
        expect(VinValidators.isValidFormat('WVWZZZ1JZ3W123456'), isTrue);
      });

      test('should reject invalid characters', () {
        expect(VinValidators.isValidFormat('1HGCM82633A12345I'), isFalse); // Contains I
        expect(VinValidators.isValidFormat('1HGCM82633A12345O'), isFalse); // Contains O
        expect(VinValidators.isValidFormat('1HGCM82633A12345Q'), isFalse); // Contains Q
      });

      test('should reject wrong length', () {
        expect(VinValidators.isValidFormat('1HGCM82633A12345'), isFalse); // Too short
        expect(VinValidators.isValidFormat('1HGCM82633A1234567'), isFalse); // Too long
      });
    });

    group('computeCheckDigit', () {
      test('should compute correct check digits', () {
        // Test with known valid VINs
        expect(VinValidators.computeCheckDigit('1HGCM82633A123456'), '6');
        expect(VinValidators.computeCheckDigit('WVWZZZ1JZ3W123456'), '3');
        expect(VinValidators.computeCheckDigit('1FTFW1ET3DFC12345'), '3');
      });

      test('should handle X as check digit', () {
        // VIN that should have X as check digit
        expect(VinValidators.computeCheckDigit('JH4KA8260MC000000'), 'X');
      });
    });

    group('isValidCheckDigit', () {
      test('should validate correct check digits', () {
        expect(VinValidators.isValidCheckDigit('1HGCM82633A123456'), isTrue);
        expect(VinValidators.isValidCheckDigit('WVWZZZ1JZ3W123456'), isTrue);
      });

      test('should reject incorrect check digits', () {
        expect(VinValidators.isValidCheckDigit('1HGCM82633A123457'), isFalse); // Wrong check digit
        expect(VinValidators.isValidCheckDigit('WVWZZZ1JZ3W123457'), isFalse); // Wrong check digit
      });

      test('should reject wrong length', () {
        expect(VinValidators.isValidCheckDigit('123'), isFalse);
      });
    });

    group('isValidVin', () {
      test('should validate complete VINs with check digit', () {
        expect(VinValidators.isValidVin('1HGCM82633A123456'), isTrue);
        expect(VinValidators.isValidVin('WVWZZZ1JZ3W123456'), isTrue);
      });

      test('should validate format only when check digit validation disabled', () {
        expect(VinValidators.isValidVin('1HGCM82633A123457', validateCheckDigit: false), isTrue);
        expect(VinValidators.isValidVin('INVALIDVIN123456', validateCheckDigit: false), isFalse);
      });

      test('should reject invalid format', () {
        expect(VinValidators.isValidVin('INVALIDVIN123456'), isFalse);
        expect(VinValidators.isValidVin('1234567890123456'), isFalse);
      });
    });
  });
}
