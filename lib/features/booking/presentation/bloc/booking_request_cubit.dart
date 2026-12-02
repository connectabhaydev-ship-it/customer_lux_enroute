import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/base_location_service.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/base_maps_service.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../data/fake/fake_pickup_time.dart';
import 'booking_request_state.dart';

/// The "Where to?" booking form: ride type, places (pickup starts at the
/// current location), the route between them, and extras.
// cache: off — a one-off booking form, filled in fresh each time
class BookingRequestCubit extends Cubit<BookingRequestState> {
  BookingRequestCubit({
    required BaseLocationService locationService,
    required BaseMapsService mapsService,
  }) : _location = locationService,
       _maps = mapsService,
       // TODO(booking): the date & time picker sets this; debug builds start
       // with FakePickupTime until then.
       super(
         BookingRequestState(
           scheduledAt: kDebugMode ? FakePickupTime.at : null,
         ),
       );

  final BaseLocationService _location;
  final BaseMapsService _maps;

  static const String _tag = 'Booking';

  /// Sets the pickup to the current location (address looked up; the field
  /// shows "Current Location" if that fails).
  Future<void> locatePickup() async {
    if (state.pickup != null) return;
    final point = await _location.currentLocation();
    if (point == null || isClosed || state.pickup != null) return;
    PlaceAddress? address;
    try {
      address = await _maps.addressAt(point);
    } on Object catch (e, s) {
      AppLogger.warning(
        'Pickup address failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
    }
    if (isClosed || state.pickup != null) return;
    emit(
      state.copyWith(
        pickup: address ?? PlaceAddress(name: '', address: '', point: point),
      ),
    );
    await _loadRoute();
  }

  Future<void> setLocations(PlaceAddress pickup, PlaceAddress? dropOff) async {
    emit(state.copyWith(pickup: pickup, dropOff: dropOff));
    await _loadRoute();
  }

  Future<void> setType(BookingType type) async {
    emit(state.copyWith(type: type));
    await _loadRoute();
  }

  void setBoosterSeat(bool value) => emit(state.copyWith(boosterSeat: value));

  void setAirportPickup(bool value) =>
      emit(state.copyWith(airportPickup: value));

  /// Route for point-to-point rides with both places; none otherwise.
  Future<void> _loadRoute() async {
    final (pickup, dropOff) = (state.pickup, state.dropOff);
    if (state.type.isHourly || pickup == null || dropOff == null) {
      emit(state.copyWith(route: const []));
      return;
    }
    try {
      final route = await _maps.route(pickup.point, dropOff.point);
      // Ignore a late answer for places that changed meanwhile.
      if (isClosed || state.pickup != pickup || state.dropOff != dropOff) {
        return;
      }
      emit(state.copyWith(route: route));
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
      if (!isClosed) emit(state.copyWith(route: const []));
    }
  }
}
