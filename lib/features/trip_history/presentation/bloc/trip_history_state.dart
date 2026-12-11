import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../domain/entities/trip_entity.dart';

/// Trip History: the upcoming and past trips loaded so far (the first page of
/// each is cached), the load status and the last error (toasted once).
@immutable
class TripHistoryState extends Equatable {
  const TripHistoryState({
    this.upcoming = const [],
    this.past = const [],
    this.apiStatus = ApiStatus.initial,
    this.hasMore = const {},
    this.loadingMore = const {},
    this.errorMessage,
  });

  final List<TripEntity> upcoming;
  final List<TripEntity> past;

  /// Loading the trips.
  final ApiStatus apiStatus;

  /// Tabs with further pages on the server (known once a page has loaded).
  final Set<TripHistoryTab> hasMore;

  /// Tabs whose next page is loading.
  final Set<TripHistoryTab> loadingMore;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  List<TripEntity> trips(TripHistoryTab tab) => switch (tab) {
    TripHistoryTab.upcoming => upcoming,
    TripHistoryTab.past => past,
  };

  /// Rides under way now, from the driver setting off to the drop-off: the
  /// dashboard's floating card.
  List<TripEntity> get underway => [
    for (final t in upcoming)
      if (t.status.isUnderway) t,
  ];

  /// Nothing to show yet: the lists show a skeleton.
  bool get isFirstLoad =>
      upcoming.isEmpty &&
      past.isEmpty &&
      (apiStatus.isLoading || apiStatus.isInitial);

  TripHistoryState copyWith({
    List<TripEntity>? upcoming,
    List<TripEntity>? past,
    ApiStatus? apiStatus,
    Set<TripHistoryTab>? hasMore,
    Set<TripHistoryTab>? loadingMore,
    String? errorMessage,
    bool clearError = false,
  }) => TripHistoryState(
    upcoming: upcoming ?? this.upcoming,
    past: past ?? this.past,
    apiStatus: apiStatus ?? this.apiStatus,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    upcoming,
    past,
    apiStatus,
    hasMore,
    loadingMore,
    errorMessage,
  ];
}
