// HistoryBloc States for managing VIN decode history.

import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../models/history_item_model.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

// Initial state
class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

// Loading state
class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

// Loaded state (success)
class HistoryLoaded extends HistoryState {
  final List<HistoryItemModel> items;
  final String? searchQuery;
  final bool isOffline;

  const HistoryLoaded({
    required this.items,
    this.searchQuery,
    this.isOffline = false,
  });

  HistoryLoaded copyWith({
    List<HistoryItemModel>? items,
    String? searchQuery,
    bool? isOffline,
  }) {
    return HistoryLoaded(
      items: items ?? this.items,
      searchQuery: searchQuery ?? this.searchQuery,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [items, searchQuery, isOffline];
}

// Empty state (no history)
class HistoryEmpty extends HistoryState {
  const HistoryEmpty();
}

// Error state
class HistoryError extends HistoryState {
  final Failure failure;
  final String message;

  const HistoryError({
    required this.failure,
    required this.message,
  });

  @override
  List<Object?> get props => [failure, message];
}

// Deleting state
class HistoryDeleting extends HistoryState {
  final String vin;

  const HistoryDeleting(this.vin);

  @override
  List<Object?> get props => [vin];
}

// Deleted state
class HistoryDeleted extends HistoryState {
  final String vin;

  const HistoryDeleted(this.vin);

  @override
  List<Object?> get props => [vin];
}

// Syncing state
class HistorySyncing extends HistoryState {
  const HistorySyncing();
}

// Synced state
class HistorySynced extends HistoryState {
  final int syncedCount;

  const HistorySynced(this.syncedCount);

  @override
  List<Object?> get props => [syncedCount];
}
