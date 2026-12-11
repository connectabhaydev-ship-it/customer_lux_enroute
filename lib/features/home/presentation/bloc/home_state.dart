import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../domain/entities/saved_place_entity.dart';

@immutable
class HomeState extends Equatable {
  const HomeState({
    this.firstName = '',
    this.savedPlaces = const [],
    this.location,
    this.address,
    this.recent = const [],
  });

  /// Signed-in user's first name; empty when unknown. Not cached.
  final String firstName;
  final List<SavedPlaceEntity> savedPlaces;

  /// The customer's position on the map; null until found. Not cached.
  final GeoPoint? location;

  /// Address of [location] (reverse-geocoded); null until found. Not cached.
  final PlaceAddress? address;

  /// Recent destinations, newest first. Stored by the booking feature, so
  /// not cached here.
  final List<PlaceAddress> recent;

  HomeState copyWith({
    String? firstName,
    List<SavedPlaceEntity>? savedPlaces,
    GeoPoint? location,
    PlaceAddress? address,
    List<PlaceAddress>? recent,
  }) => HomeState(
    firstName: firstName ?? this.firstName,
    savedPlaces: savedPlaces ?? this.savedPlaces,
    location: location ?? this.location,
    address: address ?? this.address,
    recent: recent ?? this.recent,
  );

  @override
  List<Object?> get props => [
    firstName,
    savedPlaces,
    location,
    address,
    recent,
  ];
}
