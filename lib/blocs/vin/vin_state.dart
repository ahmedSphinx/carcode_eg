part of 'vin_bloc.dart';

abstract class VinState extends Equatable {
  final String? region;
  const VinState({this.region});

  @override
  List<Object?> get props => [region];
}

class VinInitial extends VinState {
  const VinInitial({super.region});
}

class VinInputState extends VinState {
  final String text;
  final bool isValidFormat;
  final bool isValidCheckDigit;

  const VinInputState({
    required this.text,
    required this.isValidFormat,
    required this.isValidCheckDigit,
    String? region,
  }) : super(region: region);

  VinInputState copyWith({
    String? text,
    bool? isValidFormat,
    bool? isValidCheckDigit,
    String? region,
  }) {
    return VinInputState(
      text: text ?? this.text,
      isValidFormat: isValidFormat ?? this.isValidFormat,
      isValidCheckDigit: isValidCheckDigit ?? this.isValidCheckDigit,
      region: region ?? this.region,
    );
  }

  @override
  List<Object?> get props => [text, isValidFormat, isValidCheckDigit, region];
}

class VinLoading extends VinState {
  final String vin;

  const VinLoading({required this.vin, String? region}) : super(region: region);

  @override
  List<Object?> get props => [vin, region];
}

class VinSuccess extends VinState {
  final VinDataModel data;

  const VinSuccess(this.data, {String? region}) : super(region: region);

  @override
  List<Object?> get props => [data, region];
}

class VinFailure extends VinState {
  final Failure failure;

  const VinFailure(this.failure, {String? region}) : super(region: region);

  @override
  List<Object?> get props => [failure, region];
}
