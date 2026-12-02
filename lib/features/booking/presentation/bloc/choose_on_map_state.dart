import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_response/api_response.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/maps_service/place_address.dart';

/// Choose on map: where the map opened and the address under the pin.
@immutable
class ChooseOnMapState extends Equatable {
  const ChooseOnMapState({
    this.start,
    this.place,
    this.apiStatus = ApiStatus.initial,
  });

  /// Map opening point; null while the current location is found.
  final GeoPoint? start;

  /// Address under the pin; null until found (or when there is none).
  final PlaceAddress? place;

  /// Loading while the map moves or the address is looked up.
  final ApiStatus apiStatus;

  ChooseOnMapState copyWith({
    GeoPoint? start,
    PlaceAddress? place,
    ApiStatus? apiStatus,
    bool clearPlace = false,
  }) => ChooseOnMapState(
    start: start ?? this.start,
    place: clearPlace ? null : (place ?? this.place),
    apiStatus: apiStatus ?? this.apiStatus,
  );

  @override
  List<Object?> get props => [start, place, apiStatus];
}
