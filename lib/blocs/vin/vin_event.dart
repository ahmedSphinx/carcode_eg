part of 'vin_bloc.dart';

abstract class VinEvent extends Equatable {
  const VinEvent();

  @override
  List<Object?> get props => [];
}

class VinTextChanged extends VinEvent {
  final String text;
  const VinTextChanged(this.text);

  @override
  List<Object?> get props => [text];
}

class VinDecodeRequested extends VinEvent {
  final String vin;
  const VinDecodeRequested(this.vin);

  @override
  List<Object?> get props => [vin];
}

class VinDecodeFromPhotoRequested extends VinEvent {
  final String vin;
  final String imagePath; // Path to the captured photo
  const VinDecodeFromPhotoRequested({
    required this.vin,
    required this.imagePath,
  });

  @override
  List<Object?> get props => [vin, imagePath];
}

class VinRegionChanged extends VinEvent {
  final String region; // 'USA' | 'EU' | 'ASIA'
  const VinRegionChanged(this.region);

  @override
  List<Object?> get props => [region];
}

class VinClear extends VinEvent {
  const VinClear();
}
