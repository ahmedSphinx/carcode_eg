// VinBloc: Handles VIN input validation, decode requests, and scan/crop stubs.
// Pure business logic; UI listens to states for rendering.
//
// Events:
// - VinTextChanged: validate VIN as user types
// - VinDecodeRequested: trigger API decode via repository
// - VinRegionChanged: switch region (USA/EU/ASIA)
// - VinClear: clear current input/results
//
// States:
// - VinInitial
// - VinInputState (current text + isValidFormat + optionally check digit valid)
// - VinLoading
// - VinSuccess (VinDataModel)
// - VinFailure (Failure)
//
// Note: Scanner/OCR/Crop events will be added in later iteration.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/validators.dart';
import '../../models/vin_data_model.dart';
import '../../repositories/vin_repository.dart';

part 'vin_event.dart';
part 'vin_state.dart';

class VinBloc extends Bloc<VinEvent, VinState> {
  final VinRepository repository;
  String _region = 'USA';

  VinBloc({required this.repository}) : super(const VinInitial()) {
    on<VinTextChanged>(_onTextChanged);
    on<VinDecodeRequested>(_onDecodeRequested);
    on<VinDecodeFromPhotoRequested>(_onDecodeFromPhotoRequested);
    on<VinRegionChanged>(_onRegionChanged);
    on<VinClear>(_onClear);
  }

  void _onTextChanged(VinTextChanged event, Emitter<VinState> emit) {
    final text = event.text;
    final normalized = VinValidators.normalize(text);
    final validFormat = VinValidators.isValidFormat(normalized);
    final validCheck = normalized.length == 17
        ? VinValidators.isValidCheckDigit(normalized)
        : false;
    emit(VinInputState(
      text: normalized,
      isValidFormat: validFormat,
      isValidCheckDigit: validCheck,
      region: _region,
    ));
  }

  Future<void> _onDecodeRequested(
      VinDecodeRequested event, Emitter<VinState> emit) async {
    final vin = VinValidators.normalize(event.vin);
    if (!VinValidators.isValidFormat(vin)) {
      emit(VinFailure(const ValidationFailure('صيغة VIN غير صحيحة')));
      return;
    }
    emit(VinLoading(region: _region, vin: vin));
    try {
      final data = await repository.decodeVin(vin, region: _region);
      emit(VinSuccess(data, region: _region));
    } on Failure catch (f) {
      emit(VinFailure(f, region: _region));
    } catch (e, st) {
      emit(VinFailure(UnknownFailure('فشل فك VIN', cause: e, stackTrace: st),
          region: _region));
    }
  }

  Future<void> _onDecodeFromPhotoRequested(
      VinDecodeFromPhotoRequested event, Emitter<VinState> emit) async {
    final vin = VinValidators.normalize(event.vin);
    if (!VinValidators.isValidFormat(vin)) {
      emit(VinFailure(const ValidationFailure('صيغة VIN غير صحيحة')));
      return;
    }
    emit(VinLoading(region: _region, vin: vin));
    try {
      final data = await repository.decodeVinFromPhoto(
        vin,
        event.imagePath,
        region: _region,
      );
      emit(VinSuccess(data, region: _region));
    } on Failure catch (f) {
      emit(VinFailure(f, region: _region));
    } catch (e, st) {
      emit(VinFailure(UnknownFailure('فشل فك VIN من الصورة', cause: e, stackTrace: st),
          region: _region));
    }
  }

  void _onRegionChanged(VinRegionChanged event, Emitter<VinState> emit) {
    _region = event.region.toUpperCase();
    // Keep current text state if any
    if (state is VinInputState) {
      final s = state as VinInputState;
      emit(s.copyWith(region: _region));
    } else if (state is VinSuccess) {
      final s = state as VinSuccess;
      emit(VinSuccess(s.data, region: _region));
    } else if (state is VinFailure) {
      final s = state as VinFailure;
      emit(VinFailure(s.failure, region: _region));
    } else if (state is VinLoading) {
      final s = state as VinLoading;
      emit(VinLoading(region: _region, vin: s.vin));
    } else {
      emit(VinInitial(region: _region));
    }
  }

  void _onClear(VinClear event, Emitter<VinState> emit) {
    emit(VinInitial(region: _region));
  }
}
