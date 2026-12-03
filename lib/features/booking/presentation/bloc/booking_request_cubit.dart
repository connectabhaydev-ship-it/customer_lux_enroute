import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/base_location_service.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/base_maps_service.dart';
import '../../../../core/services/maps_service/place_address.dart';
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
       super(const BookingRequestState());

  final BaseLocationService _location;
  final BaseMapsService _maps;

  static const String _tag = 'Booking';

  /// The map's focus button: the customer's current position.
  Future<GeoPoint?> myLocation() => _location.currentLocation();

  /// Where the map opens: the pickup, else the position Home already read,
  /// so the map doesn't start on the default city and then jump.
  GeoPoint? get mapStart => state.pickup?.point ?? _location.cachedLocation;

  /// Opens the form: the given [dropOff] (if any), then the current
  /// location as pickup, which draws the route once both are known.
  Future<void> start({PlaceAddress? dropOff}) async {
    if (dropOff != null) emit(state.copyWith(dropOff: dropOff));
    await locatePickup();
  }

  /// Sets the pickup to the current location, reusing the one Home already
  /// read (address looked up; the field shows "Current Location" if that
  /// fails). [BookingRequestState.locatingPickup] is true meanwhile.
  Future<void> locatePickup() async {
    if (state.pickup != null) return;
    emit(state.copyWith(locatingPickup: true));
    final point = await _location.lastKnownLocation();
    if (isClosed) return;
    if (point == null || state.pickup != null) {
      emit(state.copyWith(locatingPickup: false));
      return;
    }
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
    if (isClosed) return;
    if (state.pickup != null) {
      emit(state.copyWith(locatingPickup: false));
      return;
    }
    emit(
      state.copyWith(
        pickup: address ?? PlaceAddress(name: '', address: '', point: point),
        locatingPickup: false,
      ),
    );
    await _loadRoute();
  }

  Future<void> setLocations(PlaceAddress pickup, PlaceAddress? dropOff) async {
    emit(
      state.copyWith(pickup: pickup, dropOff: dropOff, locatingPickup: false),
    );
    await _loadRoute();
  }

  Future<void> setType(BookingType type) async {
    emit(state.copyWith(type: type));
    await _loadRoute();
  }

  void setScheduledAt(DateTime at) => emit(state.copyWith(scheduledAt: at));

  void setBookedHours(int hours) => emit(state.copyWith(bookedHours: hours));

  /// Continue was tapped: fields show their errors from now on.
  void showErrors() => emit(state.copyWith(showErrors: true));

  void setBoosterSeat(bool value) => emit(state.copyWith(boosterSeat: value));

  void setAirportPickup(bool value) =>
      emit(state.copyWith(airportPickup: value));

  void setAirportTerminal(String value) =>
      emit(state.copyWith(airportTerminal: value));

  void setFlightNumber(String value) =>
      emit(state.copyWith(flightNumber: value));

  void setMeetAndGreet(bool value) => emit(state.copyWith(meetAndGreet: value));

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
