// VinRepository orchestrates VIN decoding across services and data sources.
// For MVP it calls ApiService (NHTSA) and can be extended to cache/save results.

import 'dart:io';

import '../models/vin_data_model.dart';
import '../services/api_service.dart';
import 'package:firebase_storage/firebase_storage.dart';

class VinRepository {
  final ApiService _api;
  final FirebaseStorage _storage;

  VinRepository({
    ApiService? api,
    FirebaseStorage? storage,
  })  : _api = api ?? ApiService(),
        _storage = storage ?? FirebaseStorage.instance;

  Future<VinDataModel> decodeVin(String vin, {String region = 'EGY'}) {
    return _api.decodeVin(vin, region: region);
  }

  Future<VinDataModel> decodeVinFromPhoto(
    String vin,
    String imagePath, {
    String region = 'USA',
  }) async {
    // First upload the image to Firebase Storage
    final file = File(imagePath);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${vin}_${timestamp}.jpg';
    final ref = _storage.ref().child('vin_photos/$fileName');

    await ref.putFile(file);
    final downloadUrl = await ref.getDownloadURL();

    // Decode the VIN using the API
    final vinData = await _api.decodeVin(vin, region: region);

    // Return the data with the image URL
    return vinData.copyWith(imageUrl: downloadUrl);
  }

  void dispose() {
    _api.dispose();
  }
}
