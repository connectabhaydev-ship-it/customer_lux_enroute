import 'package:meta/meta.dart';

import '../../domain/entities/saved_place_entity.dart';

// TODO(places): remove this file (and its use in HomeCubit) once the saved places API is wired.
/// Sample saved places to see the Home screen before the API exists.
/// Used in debug builds only.
@immutable
abstract final class FakeSavedPlaces {
  const FakeSavedPlaces._();

  static const List<SavedPlaceEntity> places = [
    SavedPlaceEntity(
      id: 'fake-place-1',
      name: 'Home',
      address: '89 E 42nd Street, New York',
    ),
    SavedPlaceEntity(
      id: 'fake-place-2',
      name: 'Grand Central Terminal',
      address: '89 E 42nd Street, New York',
    ),
  ];
}
