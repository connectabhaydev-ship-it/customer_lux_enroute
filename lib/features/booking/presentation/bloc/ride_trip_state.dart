import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/vehicle_option.dart';

/// Ride Summary's trip: the stops (editable there) and the chosen vehicle
/// with its fare for those stops.
@immutable
class RideTripState extends Equatable {
  const RideTripState({
    required this.draft,
    required this.vehicle,
    this.fareStatus = ApiStatus.initial,
    this.errorMessage,
  });

  final BookingDraft draft;

  /// Its `estimate` is the fare for [draft]'s stops; while a new fare is
  /// estimated it still holds the old one, shown as a skeleton.
  final VehicleOption vehicle;

  /// The fare estimate after a stop change.
  final ApiStatus fareStatus;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  bool get estimating => fareStatus.isLoading;

  /// No fare for the current stops: Continue estimates again.
  bool get fareMissing => vehicle.estimate == null;

  RideTripState copyWith({
    BookingDraft? draft,
    VehicleOption? vehicle,
    ApiStatus? fareStatus,
    String? errorMessage,
    bool clearError = false,
  }) => RideTripState(
    draft: draft ?? this.draft,
    vehicle: vehicle ?? this.vehicle,
    fareStatus: fareStatus ?? this.fareStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [draft, vehicle, fareStatus, errorMessage];
}
