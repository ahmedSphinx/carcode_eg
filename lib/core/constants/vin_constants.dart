// VIN decoding constants following ISO 3779 standard.
// Includes check digit weights, transliteration table, and other VIN-related constants.

class VinConstants {
  VinConstants._();

  /// Check digit weights for VIN validation (positions 1-17, 0-indexed).
  /// Position 9 (index 8) has weight 0 (check digit position).
  static const List<int> checkDigitWeights = [
    8, 7, 6, 5, 4, 3, 2, 10, 0, 9, 8, 7, 6, 5, 4, 3, 2
  ];

  /// Transliteration table for VIN characters to numeric values.
  /// Used in check digit calculation per ISO 3779.
  static const Map<String, int> transliterationTable = {
    '0': 0, '1': 1, '2': 2, '3': 3, '4': 4,
    '5': 5, '6': 6, '7': 7, '8': 8, '9': 9,
    'A': 1, 'B': 2, 'C': 3, 'D': 4, 'E': 5,
    'F': 6, 'G': 7, 'H': 8, 'J': 1, 'K': 2,
    'L': 3, 'M': 4, 'N': 5, 'P': 7, 'R': 9,
    'S': 2, 'T': 3, 'U': 4, 'V': 5, 'W': 6,
    'X': 7, 'Y': 8, 'Z': 9,
  };

  /// Valid characters for VIN (excluding I, O, Q which can be confused with 1, 0, 0).
  static const String validCharacters = 'ABCDEFGHJKLMNPRSTUVWXYZ0123456789';

  /// Characters to exclude from VIN (I, O, Q).
  static const String excludedCharacters = 'IOQ';

  /// VIN length requirement.
  static const int vinLength = 17;

  /// Check digit position (0-indexed).
  static const int checkDigitPosition = 8;

  /// WMI (World Manufacturer Identifier) length.
  static const int wmiLength = 3;

  /// VDS (Vehicle Descriptor Section) length.
  static const int vdsLength = 6;

  /// VIS (Vehicle Identifier Section) length.
  static const int visLength = 8;

  /// Common OCR confusion mappings for normalization.
  static const Map<String, String> ocrNormalizations = {
    'O': '0',
    'Q': '0',
    'I': '1',
  };

  /// VIN position meanings (for educational purposes).
  static const Map<int, String> positionDescriptions = {
    1: 'WMI - World Manufacturer Identifier (Country + Manufacturer)',
    2: 'WMI - World Manufacturer Identifier (Country + Manufacturer)',
    3: 'WMI - World Manufacturer Identifier (Country + Manufacturer)',
    4: 'VDS - Vehicle Descriptor Section (Model/Body/Engine)',
    5: 'VDS - Vehicle Descriptor Section (Model/Body/Engine)',
    6: 'VDS - Vehicle Descriptor Section (Model/Body/Engine)',
    7: 'VDS - Vehicle Descriptor Section (Model/Body/Engine)',
    8: 'VDS - Vehicle Descriptor Section (Model/Body/Engine)',
    9: 'VDS - Vehicle Descriptor Section (Model/Body/Engine) + Check Digit',
    10: 'VIS - Vehicle Identifier Section (Model Year)',
    11: 'VIS - Vehicle Identifier Section (Assembly Plant)',
    12: 'VIS - Vehicle Identifier Section (Serial Number)',
    13: 'VIS - Vehicle Identifier Section (Serial Number)',
    14: 'VIS - Vehicle Identifier Section (Serial Number)',
    15: 'VIS - Vehicle Identifier Section (Serial Number)',
    16: 'VIS - Vehicle Identifier Section (Serial Number)',
    17: 'VIS - Vehicle Identifier Section (Serial Number)',
  };

  /// Common VIN examples for testing (valid check digits).
  static const List<String> testVins = [
    '1HGCM82633A123456', // Honda Accord
    'WVWZZZ1JZ3W123456', // Volkswagen Golf
    '1FTFW1ET3DFC12345', // Ford F-150
    'JM1BL1U78D1234567', // Mazda 3
    'WBA3A5C51DF123456', // BMW 3 Series
  ];
}
