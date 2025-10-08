// HistoryBloc manages VIN decode history with offline support.
// Streams history from Firestore and caches locally with Hive.

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/failures.dart';
import '../../models/history_item_model.dart';
import '../../repositories/history_repository.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final HistoryRepository repository;
  StreamSubscription? _historySubscription;

  HistoryBloc({required this.repository}) : super(const HistoryInitial()) {
    on<HistoryLoadRequested>(_onLoadRequested);
    on<HistoryCachedLoadRequested>(_onCachedLoadRequested);
    on<HistorySearchChanged>(_onSearchChanged);
    on<HistoryItemDeleted>(_onItemDeleted);
    on<HistoryCleared>(_onCleared);
    on<HistoryPdfStatusUpdated>(_onPdfStatusUpdated);
    on<HistorySyncRequested>(_onSyncRequested);
    on<HistoryItemSaved>(_onItemSaved);
    on<HistoryRefreshed>(_onRefreshed);
  }

  Future<void> _onLoadRequested(
    HistoryLoadRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistoryLoading());

    try {
      // Cancel previous subscription
      await _historySubscription?.cancel();

      // First, try to load cached data
      final cached = repository.getCachedHistory();
      if (cached.isNotEmpty) {
        emit(HistoryLoaded(
          items: cached,
          searchQuery: event.searchQuery,
          isOffline: true,
        ));
      }

      // Subscribe to history stream for real-time updates
      await emit.onEach<List<HistoryItemModel>>(
        repository.getHistoryStream(
          event.uid,
          limit: event.limit,
          searchQuery: event.searchQuery,
        ),
        onData: (items) {
          emit(HistoryLoaded(
            items: items,
            searchQuery: event.searchQuery,
            isOffline: false,
          ));
        },
        onError: (error, stackTrace) {
          // On error, if no cached data was loaded, try cached again
          if (cached.isEmpty) {
            add(const HistoryCachedLoadRequested());
          }
        },
      );
    } catch (e) {
      if (e is Failure) {
        emit(HistoryError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(HistoryError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل تحميل السجل',
        ));
      }
    }
  }

  Future<void> _onCachedLoadRequested(
    HistoryCachedLoadRequested event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      final cached = repository.getCachedHistory();
      if (cached.isEmpty) {
        emit(const HistoryEmpty());
      } else {
        emit(HistoryLoaded(
          items: cached,
          isOffline: true,
        ));
      }
    } catch (e) {
      if (e is Failure) {
        emit(HistoryError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(const HistoryEmpty());
      }
    }
  }

  Future<void> _onSearchChanged(
    HistorySearchChanged event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is HistoryLoaded) {
      final currentState = state as HistoryLoaded;

      // If we have online data, filter it locally
      if (!currentState.isOffline && currentState.items.isNotEmpty) {
        final filtered = currentState.items.where((item) {
          return item.vin.toLowerCase().contains(event.query.toLowerCase());
        }).toList();

        emit(currentState.copyWith(
          items: filtered,
          searchQuery: event.query,
        ));
      } else {
        // For offline data, filter cached data
        final cached = repository.getCachedHistory();
        final filtered = cached.where((item) {
          return item.vin.toLowerCase().contains(event.query.toLowerCase());
        }).toList();

        emit(HistoryLoaded(
          items: filtered,
          searchQuery: event.query,
          isOffline: true,
        ));
      }
    }
  }

  Future<void> _onItemDeleted(
    HistoryItemDeleted event,
    Emitter<HistoryState> emit,
  ) async {
    emit(HistoryDeleting(event.vin));

    try {
      await repository.deleteHistoryItem(event.uid, event.vin);
      emit(HistoryDeleted(event.vin));

      // Reload history
      add(HistoryLoadRequested(uid: event.uid));
    } catch (e) {
      if (e is Failure) {
        emit(HistoryError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(HistoryError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل حذف العنصر',
        ));
      }
    }
  }

  Future<void> _onCleared(
    HistoryCleared event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistoryLoading());

    try {
      await repository.clearHistory(event.uid);
      emit(const HistoryEmpty());
    } catch (e) {
      if (e is Failure) {
        emit(HistoryError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(HistoryError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل مسح السجل',
        ));
      }
    }
  }

  Future<void> _onPdfStatusUpdated(
    HistoryPdfStatusUpdated event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      await repository.updatePdfStatus(event.uid, event.vin, event.generated);

      // Update current state if loaded
      if (state is HistoryLoaded) {
        final currentState = state as HistoryLoaded;
        final updatedItems = currentState.items.map((item) {
          if (item.vin == event.vin) {
            return item.copyWith(pdfGenerated: event.generated);
          }
          return item;
        }).toList();

        emit(currentState.copyWith(items: updatedItems));
      }
    } catch (e) {
      // Silent fail for PDF status update
    }
  }

  Future<void> _onSyncRequested(
    HistorySyncRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistorySyncing());

    try {
      await repository.syncOfflineQueue(event.uid);
      emit(const HistorySynced(0)); // TODO: Return actual count

      // Reload history after sync
      add(HistoryLoadRequested(uid: event.uid));
    } catch (e) {
      if (e is Failure) {
        emit(HistoryError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(HistoryError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل المزامنة',
        ));
      }
    }
  }

  Future<void> _onItemSaved(
    HistoryItemSaved event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      await repository.saveVinDecode(uid: event.uid, vinData: event.vinData);
    } catch (e) {
      // Silent fail for saving
    }
  }

  Future<void> _onRefreshed(
    HistoryRefreshed event,
    Emitter<HistoryState> emit,
  ) async {
    // Simply reload
    add(HistoryLoadRequested(uid: event.uid));
  }

  @override
  Future<void> close() {
    _historySubscription?.cancel();
    return super.close();
  }
}
