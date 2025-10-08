import 'dart:developer' show log, inspect;

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class AppLogging {
  static const String _reset = '\x1B[0m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _red = '\x1B[31m';

  static void logInfo(Object message, {String? name}) {
    if (kDebugMode) {
      print('$_green[INFO] ${name ?? 'AppInfo'}: $message$_reset');
    }
  }

  static logFormattedMap(Map<dynamic, dynamic> map, {int indentLevel = 0}) {
    final indent = '  ' * indentLevel;
    final buffer = StringBuffer();

    map.forEach((key, value) {
      if (value is Map) {
        buffer.writeln('$indent$key:');
        buffer.write(logFormattedMap(value, indentLevel: indentLevel + 1));
      } else {
        buffer.writeln('$indent$key: $value');
      }
    });

    // Only log at top level. KNAPV81BGRK300279
    if (indentLevel == 0) {
      log(buffer.toString());
    }

    return buffer.toString();
  }

  void logMapFormatted(Map<dynamic, dynamic> map) {
    final keys = map.keys.join('  ');
    final values = map.values.join('\n ');

    final formattedOutput = 'Keys:\n$keys\n\nValues:\n$values';

    log(formattedOutput);
  }

  static void logWarning(
    Object message, {
    String? name,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      AppLogging.logInfo(
        '$_yellow[WARNING] ${name ?? 'AppWarning'}: $message$_reset',
      );
      if (error != null) AppLogging.logInfo('$_yellow  Error: $error$_reset');
      if (stackTrace != null)
        AppLogging.logInfo('$_yellow  StackTrace: $stackTrace$_reset');
    }
  }

  static void logError(
    String message, {
    String? name,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      AppLogging.logInfo('$_red[ERROR] ${name ?? 'AppError'}: $message$_reset');
      if (error != null) AppLogging.logInfo('$_red  Error: $error$_reset');
      if (stackTrace != null)
        AppLogging.logInfo('$_red  StackTrace: $stackTrace$_reset');
    } else {
      FirebaseCrashlytics.instance.recordError(error, stackTrace);
    }
  }

  static void inspec(Object object) {
    if (kDebugMode) {
      inspect(object);
    }
  }
}
