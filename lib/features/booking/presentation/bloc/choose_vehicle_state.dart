import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/vehicle_option.dart';

/// Choose your Ride: the cached vehicle catalogue, the vehicles for this
/// trip with their estimated fares, and the selection.
@immutable
class ChooseVehicleState extends Equatable {
  const ChooseVehicleState({
    this.vehicles = const [],
    this.options = const [],
    this.distanceKm,
    this.selectedId,
    this.apiStatus = ApiStatus.initial,
    this.estimating = false,
    this.errorMessage,
  });

  /// Every vehicle from the last vehicle summary (cached, no fares).
  final List<VehicleOption> vehicles;

  /// The vehicles that offer this trip, with their fares once estimated.
  final List<VehicleOption> options;
  final double? distanceKm;
  final String? selectedId;

  /// Loading the vehicles.
  final ApiStatus apiStatus;

  /// Fares are being estimated (their text shows a skeleton).
  final bool estimating;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  VehicleOption? get selected =>
      options.where((o) => o.id == selectedId).firstOrNull;

  ChooseVehicleState copyWith({
    List<VehicleOption>? vehicles,
    List<VehicleOption>? options,
    String? selectedId,
    ApiStatus? apiStatus,
    bool? estimating,
    String? errorMessage,
    bool clearError = false,
  }) => ChooseVehicleState(
    vehicles: vehicles ?? this.vehicles,
    options: options ?? this.options,
    distanceKm: distanceKm,
    selectedId: selectedId ?? this.selectedId,
    apiStatus: apiStatus ?? this.apiStatus,
    estimating: estimating ?? this.estimating,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    vehicles,
    options,
    distanceKm,
    selectedId,
    apiStatus,
    estimating,
    errorMessage,
  ];
}
