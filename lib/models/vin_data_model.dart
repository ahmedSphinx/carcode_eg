// VinDataModel parses data returned from NHTSA Decode VIN API and similar providers.
// NHTSA format reference: https://vpic.nhtsa.dot.gov/api/vehicles/decodevin/{vin}?format=json
// The API returns { Results: [ { Variable: "...", Value: "..." }, ... ] }.
// We map important fields, but also preserve the raw map for completeness.
// This model is flexible to support multiple regions/providers.

import 'package:equatable/equatable.dart';

class VinDataModel extends Equatable {
  final String vin;
  final String? make;
  final String? model;
  final String? modelYear;
  final String? bodyClass;
  final String? engineModel;
  final String? engineCylinders;
  final String? engineDisplacement;
  final String? fuelTypePrimary;
  final String? vehicleType;
  final String? plantCountry;
  final String? plantCity;
  final String? imageUrl; // URL of captured photo used for VIN decoding
  final Map<String, dynamic> raw; // raw key/value parsed from API

  const VinDataModel({
    required this.vin,
    this.make,
    this.model,
    this.modelYear,
    this.bodyClass,
    this.engineModel,
    this.engineCylinders,
    this.engineDisplacement,
    this.fuelTypePrimary,
    this.vehicleType,
    this.plantCountry,
    this.plantCity,
    this.imageUrl,
    this.raw = const {},
  });

  VinDataModel copyWith({
    String? vin,
    String? make,
    String? model,
    String? modelYear,
    String? bodyClass,
    String? engineModel,
    String? engineCylinders,
    String? engineDisplacement,
    String? fuelTypePrimary,
    String? vehicleType,
    String? plantCountry,
    String? plantCity,
    String? imageUrl,
    Map<String, dynamic>? raw,
  }) {
    return VinDataModel(
      vin: vin ?? this.vin,
      make: make ?? this.make,
      model: model ?? this.model,
      modelYear: modelYear ?? this.modelYear,
      bodyClass: bodyClass ?? this.bodyClass,
      engineModel: engineModel ?? this.engineModel,
      engineCylinders: engineCylinders ?? this.engineCylinders,
      engineDisplacement: engineDisplacement ?? this.engineDisplacement,
      fuelTypePrimary: fuelTypePrimary ?? this.fuelTypePrimary,
      vehicleType: vehicleType ?? this.vehicleType,
      plantCountry: plantCountry ?? this.plantCountry,
      plantCity: plantCity ?? this.plantCity,
      imageUrl: imageUrl ?? this.imageUrl,
      raw: raw ?? this.raw,
    );
  }

  Map<String, dynamic> toJson() => {
        'vin': vin,
        'make': make,
        'model': model,
        'modelYear': modelYear,
        'bodyClass': bodyClass,
        'engineModel': engineModel,
        'engineCylinders': engineCylinders,
        'engineDisplacement': engineDisplacement,
        'fuelTypePrimary': fuelTypePrimary,
        'vehicleType': vehicleType,
        'plantCountry': plantCountry,
        'plantCity': plantCity,
        'imageUrl': imageUrl,
        'raw': raw,
      };

  factory VinDataModel.fromJson(Map<String, dynamic> json) {
    return VinDataModel(
      vin: json['vin'] ?? '',
      make: json['make'],
      model: json['model'],
      modelYear: json['modelYear'],
      bodyClass: json['bodyClass'],
      engineModel: json['engineModel'],
      engineCylinders: json['engineCylinders'],
      engineDisplacement: json['engineDisplacement'],
      fuelTypePrimary: json['fuelTypePrimary'],
      vehicleType: json['vehicleType'],
      plantCountry: json['plantCountry'],
      plantCity: json['plantCity'],
      imageUrl: json['imageUrl'],
      raw: (json['raw'] as Map<String, dynamic>?) ?? {},
    );
  }

  factory VinDataModel.fromNhtsa(Map<String, dynamic> json, String vin) {
    // Flatten Results -> map of Variable: Value
    final results = (json['Results'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();

    final flat = <String, dynamic>{};
    for (final item in results) {
      final key = (item['Variable'] ?? '').toString().trim();
      final value = item['Value'];
      if (key.isNotEmpty && value != null && value.toString().trim().isNotEmpty) {
        flat[key] = value;
      }
    }

    // Map common variables
    String? _v(String k) => flat[k]?.toString();

    return VinDataModel(
      vin: vin,
      make: _v('Make') ?? _v('Manufacturer Name'),
      model: _v('Model'),
      modelYear: _v('Model Year'),
      bodyClass: _v('Body Class'),
      engineModel: _v('Engine Model'),
      engineCylinders: _v('Engine Number of Cylinders'),
      engineDisplacement: _v('Displacement (L)') ?? _v('Engine Displacement (L)'),
      fuelTypePrimary: _v('Fuel Type - Primary'),
      vehicleType: _v('Vehicle Type'),
      plantCountry: _v('Plant Country'),
      plantCity: _v('Plant City'),
      raw: flat,
    );
  }

  @override
  List<Object?> get props => [vin, make, model, modelYear, vehicleType];
}
