import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/network/api_response/api_response.dart';
import '../../../../core/services/location_service/base_location_service.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/base_maps_service.dart';
import 'choose_on_map_state.dart';

/// Choose on map: the customer moves the map under a fixed centre pin; the
/// address at the centre is looked up each time the map stops.
// cache: off — a one-off picker
class ChooseOnMapCubit extends Cubit<ChooseOnMapState> {
  ChooseOnMapCubit({
    required BaseLocationService locationService,
    required BaseMapsService mapsService,
  }) : _location = locationService,
       _maps = mapsService,
       super(const ChooseOnMapState());

  final BaseLocationService _location;
  final BaseMapsService _maps;

  /// Counts lookups so only the latest answer is shown.
  int _lookup = 0;

  static const String _tag = 'ChooseOnMap';

  /// Opens at [initial], else the current location, else a default city.
  Future<void> start(GeoPoint? initial) async {
    final start =
        initial ??
        await _location.lastKnownLocation() ??
        AppConstants.defaultMapCenter;
    if (!isClosed) emit(state.copyWith(start: start));
  }

  /// The map's focus button: the customer's current position.
  Future<GeoPoint?> myLocation() => _location.currentLocation();

  void cameraMoveStarted() =>
      emit(state.copyWith(apiStatus: ApiStatus.loading));

  Future<void> cameraIdle(GeoPoint point) async {
    final lookup = ++_lookup;
    emit(state.copyWith(apiStatus: ApiStatus.loading));
    try {
      final place = await _maps.addressAt(point);
      if (isClosed || lookup != _lookup) return;
      emit(
        state.copyWith(
          place: place,
          clearPlace: place == null,
          apiStatus: ApiStatus.success,
        ),
      );
    } on Object catch (e, s) {
      AppLogger.warning(
        'Pin address failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      if (isClosed || lookup != _lookup) return;
      emit(state.copyWith(clearPlace: true, apiStatus: ApiStatus.error));
    }
  }
}
