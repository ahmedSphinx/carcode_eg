// HistoryBloc Events for managing VIN decode history.

import 'package:equatable/equatable.dart';

import '../../models/vin_data_model.dart';

abstract class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

// Load history from Firestore (with optional search)
class HistoryLoadRequested extends HistoryEvent {
  final String uid;
  final String? searchQuery;
  final int limit;

  const HistoryLoadRequested({
    required this.uid,
    this.searchQuery,
    this.limit = 50,
  });

  @override
  List<Object?> get props => [uid, searchQuery, limit];
}

// Load cached history (offline)
class HistoryCachedLoadRequested extends HistoryEvent {
  const HistoryCachedLoadRequested();
}

// Search history
class HistorySearchChanged extends HistoryEvent {
  final String query;

  const HistorySearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

// Delete history item
class HistoryItemDeleted extends HistoryEvent {
  final String uid;
  final String vin;

  const HistoryItemDeleted({
    required this.uid,
    required this.vin,
  });

  @override
  List<Object?> get props => [uid, vin];
}

// Clear all history
class HistoryCleared extends HistoryEvent {
  final String uid;

  const HistoryCleared(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Update PDF status
class HistoryPdfStatusUpdated extends HistoryEvent {
  final String uid;
  final String vin;
  final bool generated;

  const HistoryPdfStatusUpdated({
    required this.uid,
    required this.vin,
    required this.generated,
  });

  @override
  List<Object?> get props => [uid, vin, generated];
}

// Sync offline queue
class HistorySyncRequested extends HistoryEvent {
  final String uid;

  const HistorySyncRequested(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Save history item
class HistoryItemSaved extends HistoryEvent {
  final String uid;
  final VinDataModel vinData;

  const HistoryItemSaved({
    required this.uid,
    required this.vinData,
  });

  @override
  List<Object?> get props => [uid, vinData];
}

// Refresh history
class HistoryRefreshed extends HistoryEvent {
  final String uid;

  const HistoryRefreshed(this.uid);

  @override
  List<Object?> get props => [uid];
}
