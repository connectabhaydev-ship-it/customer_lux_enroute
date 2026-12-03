import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_response/api_response.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../../../core/services/maps_service/place_suggestion.dart';

/// Choose Locations: the chosen places, recent destinations and search.
@immutable
class ChooseLocationState extends Equatable {
  const ChooseLocationState({
    this.pickup,
    this.dropOff,
    this.recent = const [],
    this.suggestions = const [],
    this.searching = false,
    this.searchStatus = ApiStatus.initial,
  });

  final PlaceAddress? pickup;
  final PlaceAddress? dropOff;
  final List<PlaceAddress> recent;
  final List<PlaceSuggestion> suggestions;

  /// The active field has a query; suggestions show instead of recents.
  final bool searching;
  final ApiStatus searchStatus;

  ChooseLocationState copyWith({
    PlaceAddress? pickup,
    PlaceAddress? dropOff,
    List<PlaceAddress>? recent,
    List<PlaceSuggestion>? suggestions,
    bool? searching,
    ApiStatus? searchStatus,
  }) => ChooseLocationState(
    pickup: pickup ?? this.pickup,
    dropOff: dropOff ?? this.dropOff,
    recent: recent ?? this.recent,
    suggestions: suggestions ?? this.suggestions,
    searching: searching ?? this.searching,
    searchStatus: searchStatus ?? this.searchStatus,
  );

  /// Clears one place (the customer is typing a new one).
  ChooseLocationState withoutPlace({required bool pickup}) =>
      ChooseLocationState(
        pickup: pickup ? null : this.pickup,
        dropOff: pickup ? dropOff : null,
        recent: recent,
        suggestions: suggestions,
        searching: searching,
        searchStatus: searchStatus,
      );

  @override
  List<Object?> get props => [
    pickup,
    dropOff,
    recent,
    suggestions,
    searching,
    searchStatus,
  ];
}
