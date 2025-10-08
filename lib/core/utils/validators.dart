// VIN validation utilities following ISO 3779 rules.
// - VIN length must be 17
// - Allowed characters: digits and capital letters excluding I, O, Q
// - Check digit at position 9 (index 8) can be 0-9 or 'X'
// Includes basic normalization helpers for OCR (e.g., O->0, I->1, Q->0).

import '../constants/vin_constants.dart';

class VinValidators {
  VinValidators._();

  // Regex: 17 chars, uppercase letters/digits, excluding I,O,Q
  static final RegExp vinPattern = RegExp(r'^[A-HJ-NPR-Z0-9]{17}$');

  /// Normalize potential OCR confusions: O->0, Q->0, I->1, lowercase->uppercase.
  static String normalize(String input) {
    final upper = input.toUpperCase().trim();
    String normalized = upper;
    for (final entry in VinConstants.ocrNormalizations.entries) {
      normalized = normalized.replaceAll(entry.key, entry.value);
    }
    return normalized;
  }

  /// Basic format validation for VIN.
  static bool isValidFormat(String vin) {
    final normalized = normalize(vin);
    return vinPattern.hasMatch(normalized);
  }

  /// Compute VIN check digit per ISO 3779.
  /// Returns '0'-'9' or 'X'.
  static String computeCheckDigit(String vin) {
    final n = normalize(vin);
    int sum = 0;
    for (int i = 0; i < VinConstants.vinLength; i++) {
      final char = n[i];
      final value = VinConstants.transliterationTable[char] ?? 0;
      sum += value * VinConstants.checkDigitWeights[i];
    }
    final remainder = sum % 11;
    return remainder == 10 ? 'X' : remainder.toString();
  }

  /// Validate the check digit (position 9).
  static bool isValidCheckDigit(String vin) {
    if (vin.length != VinConstants.vinLength) return false;
    final n = normalize(vin);
    final expected = computeCheckDigit(n);
    final actual = n[VinConstants.checkDigitPosition];
    return expected == actual;
  }

  /// Full validation: format and check digit.
  static bool isValidVin(String vin, {bool validateCheckDigit = true}) {
    if (!isValidFormat(vin)) return false;
    if (!validateCheckDigit) return true;
    return isValidCheckDigit(vin);
  }
}
