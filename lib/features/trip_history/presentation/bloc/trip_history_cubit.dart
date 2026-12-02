import 'package:flutter/foundation.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../data/fake/fake_trips.dart';
import '../../data/models/trip_model.dart';
import 'trip_history_state.dart';

/// Upcoming and past trips, cached so the tab opens with the last data.
class TripHistoryCubit extends HydratedCubit<TripHistoryState> {
  // TODO(trips): remove the FakeTrips fallback once the trips API is wired;
  // the default becomes `const TripHistoryState()`.
  TripHistoryCubit([TripHistoryState? initialState])
    : super(
        initialState ??
            (kDebugMode ? FakeTrips.state : const TripHistoryState()),
      );

  // TODO(trips): load the first page of upcoming and past trips from the trips
  // API once it's available (silent refresh: keep the shown trips on failure).

  @override
  TripHistoryState? fromJson(Map<String, dynamic> json) {
    try {
      List<TripModel> trips(String key) => [
        for (final item in json[key] as List? ?? const [])
          TripModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
      final restored = TripHistoryState(
        upcoming: trips('upcoming'),
        past: trips('past'),
      );
      // TODO(trips): remove with FakeTrips; an empty cache from an earlier run
      // would otherwise hide the fake trips.
      if (kDebugMode && restored.upcoming.isEmpty && restored.past.isEmpty) {
        return FakeTrips.state;
      }
      return restored;
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(TripHistoryState state) => {
    'upcoming': [
      for (final t in state.upcoming) TripModel.fromEntity(t).toJson(),
    ],
    'past': [for (final t in state.past) TripModel.fromEntity(t).toJson()],
  };
}
