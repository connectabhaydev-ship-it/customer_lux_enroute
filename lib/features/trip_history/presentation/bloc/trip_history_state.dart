import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/trip_entity.dart';

/// Trip History: the first page of upcoming and past trips (cached), the
/// load status and the last error (toasted once).
@immutable
class TripHistoryState extends Equatable {
  const TripHistoryState({
    this.upcoming = const [],
    this.past = const [],
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  final List<TripEntity> upcoming;
  final List<TripEntity> past;

  /// Loading the trips.
  final ApiStatus apiStatus;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// Nothing to show yet: the lists show a skeleton.
  bool get isFirstLoad =>
      upcoming.isEmpty &&
      past.isEmpty &&
      (apiStatus.isLoading || apiStatus.isInitial);

  TripHistoryState copyWith({
    List<TripEntity>? upcoming,
    List<TripEntity>? past,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => TripHistoryState(
    upcoming: upcoming ?? this.upcoming,
    past: past ?? this.past,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [upcoming, past, apiStatus, errorMessage];
}
