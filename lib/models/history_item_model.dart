// HistoryItemModel represents a single VIN decode entry in user's history.
// Stored in Firestore under users/{uid}/history/{vin}.



import 'package:carcode_eg/services/logging_service.dart';
import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'vin_data_model.dart';

class HistoryItemModel extends Equatable {
  final String id; // Document ID (usually the VIN)
  final String vin;
  final VinDataModel decodedData;
  final DateTime timestamp;
  final bool pdfGenerated;

  const HistoryItemModel({
    required this.id,
    required this.vin,
    required this.decodedData,
    required this.timestamp,
    this.pdfGenerated = false,
  });

  HistoryItemModel copyWith({
    String? id,
    String? vin,
    VinDataModel? decodedData,
    DateTime? timestamp,
    bool? pdfGenerated,
  }) {
    return HistoryItemModel(
      id: id ?? this.id,
      vin: vin ?? this.vin,
      decodedData: decodedData ?? this.decodedData,
      timestamp: timestamp ?? this.timestamp,
      pdfGenerated: pdfGenerated ?? this.pdfGenerated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vin': vin,
      'decodedData': decodedData.toJson(),
      'timestamp': Timestamp.fromDate(timestamp),
      'pdfGenerated': pdfGenerated,
    };
  }

  factory HistoryItemModel.fromJson(Map<String, dynamic> json, String id) {
     return HistoryItemModel(
      id: id,
      vin: json['vin'] ?? 'vin',
      decodedData: VinDataModel.fromJson(
        json['decodedData'] ?? {},
      ),
      timestamp: (json['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pdfGenerated: json['pdfGenerated'] ?? false,
    );
  }

  // For local cache (Hive) - uses millisecondsSinceEpoch
  factory HistoryItemModel.fromCache(Map<String, dynamic> json, String id) {
    return HistoryItemModel(
      id: id,
      vin: json['vin'] ?? '',
      decodedData: VinDataModel.fromJson(
        json['decodedData'] ?? {},
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        json['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      pdfGenerated: json['pdfGenerated'] ?? false,
    );
  }

  Map<String, dynamic> toCacheJson() {
    return {
      'vin': vin,
      'decodedData': decodedData.toJson(),
      'timestamp': timestamp.millisecondsSinceEpoch,
      'pdfGenerated': pdfGenerated,
    };
  }

  @override
  List<Object?> get props => [id, vin, timestamp, pdfGenerated];
}
