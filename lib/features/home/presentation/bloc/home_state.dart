import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/services/location_service/geo_point.dart';
import '../../domain/entities/saved_place_entity.dart';

@immutable
class HomeState extends Equatable {
  const HomeState({
    this.firstName = '',
    this.savedPlaces = const [],
    this.location,
  });

  /// Signed-in user's first name; empty when unknown. Not cached.
  final String firstName;
  final List<SavedPlaceEntity> savedPlaces;

  /// The customer's position on the map; null until found. Not cached.
  final GeoPoint? location;

  HomeState copyWith({
    String? firstName,
    List<SavedPlaceEntity>? savedPlaces,
    GeoPoint? location,
  }) => HomeState(
    firstName: firstName ?? this.firstName,
    savedPlaces: savedPlaces ?? this.savedPlaces,
    location: location ?? this.location,
  );

  @override
  List<Object?> get props => [firstName, savedPlaces, location];
}
