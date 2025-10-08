// ApiService: Handles network calls to VIN decoding providers (NHTSA primary).
// - Uses http with timeout and simple retry policy.
// - Maps errors to Failure hierarchy for consistent error handling.

import 'dart:async';
import 'dart:convert';
import 'package:carcode_eg/services/logging_service.dart';
import 'package:http/http.dart' as http;

import '../core/errors/failures.dart';
import '../models/vin_data_model.dart';
import '../core/utils/validators.dart';

class ApiService {
  ApiService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
    this.maxRetries = 2,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;
  final int maxRetries;

  /// Decode VIN via region-aware provider. Currently supports:
  /// - USA (NHTSA VPIC)
  /// - EU/ASIA: TODO stubs fallback to NHTSA for now
  Future<VinDataModel> decodeVin(String vin, {String region = 'USA'}) async {
    final normalized = VinValidators.normalize(vin);
    if (!VinValidators.isValidFormat(normalized)) {
      throw const ValidationFailure('VIN format غير صالح');
    }

    try {
      switch (region.toUpperCase()) {
        case 'USA':
          return await _decodeViaNhtsa(normalized);
        case 'EU':
        case 'ASIA':
          // TODO: Implement regional providers; fallback to NHTSA for MVP.
          return await _decodeViaNhtsa(normalized);
        default:
          return await _decodeViaNhtsa(normalized);
      }
    } on Failure {
      rethrow;
    } catch (e, st) {
      throw UnknownFailure(
        'حدث خطأ غير متوقع أثناء فك VIN',
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<VinDataModel> _decodeViaNhtsa(String vin) async {
    final url = Uri.parse(
      'https://vpic.nhtsa.dot.gov/api/vehicles/decodevin/$vin?format=json',
    );

    int attempt = 0;
    while (true) {
      attempt++;
      try {
        final resp = await _client.get(url).timeout(timeout);
        if (resp.statusCode == 200) {
          final map = jsonDecode(resp.body) as Map<String, dynamic>;
          AppLogging.logFormattedMap(map);
          final model = VinDataModel.fromNhtsa(map, vin);

          // NHTSA may return little info for invalid VINs; use simple heuristic
          if ((model.make == null || model.model == null) &&
              (model.raw.isEmpty)) {
            throw const ApiFailure(
              'VIN غير موجود أو غير مدعوم',
              statusCode: 404,
            );
          }
          return model;
        } else {
          throw ApiFailure('فشل الطلب إلى NHTSA', statusCode: resp.statusCode);
        }
      } on TimeoutException catch (e, st) {
        if (attempt > maxRetries) {
          throw TimeoutFailure(
            'انتهت مهلة الاتصال بـ NHTSA',
            cause: e,
            stackTrace: st,
          );
        }
        await Future.delayed(Duration(milliseconds: 400 * attempt));
      } on http.ClientException catch (e, st) {
        if (attempt > maxRetries) {
          throw NetworkFailure(
            'خطأ في الشبكة أثناء الاتصال بـ NHTSA',
            cause: e,
            stackTrace: st,
          );
        }
        await Future.delayed(Duration(milliseconds: 400 * attempt));
      }
    }
  }

  void dispose() {
    _client.close();
  }
}
