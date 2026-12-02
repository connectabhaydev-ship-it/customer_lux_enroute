import 'package:meta/meta.dart';

import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/maps_service/place_address.dart';

// TODO(places): remove this file (and its use in ChooseLocationCubit) once
// the recent destinations API is wired.
/// Sample recent destinations to see Choose Locations before the API exists.
/// Used in debug builds only.
@immutable
abstract final class FakeRecentDestinations {
  const FakeRecentDestinations._();

  static const List<PlaceAddress> places = [
    PlaceAddress(
      placeId: 'fake-recent-1',
      name: 'Grand Central Terminal',
      address: '89 E 42nd Street, New York',
      point: GeoPoint(40.7527, -73.9772),
    ),
    PlaceAddress(
      placeId: 'fake-recent-2',
      name: 'Grand Central Madison',
      address: '42nd Street, New York',
      point: GeoPoint(40.7540, -73.9765),
    ),
    PlaceAddress(
      placeId: 'fake-recent-3',
      name: 'JFK Airport',
      address: 'Queens, New York 11430',
      point: GeoPoint(40.6413, -73.7781),
    ),
  ];
}
