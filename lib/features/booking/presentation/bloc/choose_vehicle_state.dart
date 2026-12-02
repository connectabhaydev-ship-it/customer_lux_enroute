import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/vehicle_option.dart';

/// Choose your Ride: the vehicles, the route distance and the selection.
@immutable
class ChooseVehicleState extends Equatable {
  const ChooseVehicleState({
    this.options = const [],
    this.distanceKm,
    this.selectedId,
  });

  final List<VehicleOption> options;
  final double? distanceKm;
  final String? selectedId;

  ChooseVehicleState copyWith({String? selectedId}) => ChooseVehicleState(
    options: options,
    distanceKm: distanceKm,
    selectedId: selectedId ?? this.selectedId,
  );

  @override
  List<Object?> get props => [options, distanceKm, selectedId];
}
