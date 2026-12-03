import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/trip_entity.dart';

/// One trip kept live: the trip (cached per id), the load status and the
/// last error (toasted once).
@immutable
class TripDetailsState extends Equatable {
  const TripDetailsState({
    this.trip,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  /// Null until loaded when the screen was opened by id only.
  final TripEntity? trip;
  final ApiStatus apiStatus;
  final String? errorMessage;

  TripDetailsState copyWith({
    TripEntity? trip,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => TripDetailsState(
    trip: trip ?? this.trip,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [trip, apiStatus, errorMessage];
}
