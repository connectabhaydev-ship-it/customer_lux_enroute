import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/base_location_service.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/base_maps_service.dart';
import '../../../../core/services/maps_service/driving_route.dart';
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
  /// read. If its address can't be looked up the pickup stays empty, so the
  /// customer has to choose one before continuing.
  /// [BookingRequestState.locatingPickup] is true meanwhile.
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
    if (address == null || state.pickup != null) {
      emit(state.copyWith(locatingPickup: false));
      return;
    }
    emit(state.copyWith(pickup: address, locatingPickup: false));
    await _loadRoute();
  }

  /// Sets the chosen places. The old route goes at once, so the map fits the
  /// new places and then the new route, even when only the pickup changed
  /// (both routes end at the same drop-off).
  Future<void> setLocations(PlaceAddress pickup, PlaceAddress? dropOff) async {
    final next = state.copyWith(
      pickup: pickup,
      dropOff: dropOff,
      locatingPickup: false,
    );
    final changed =
        next.pickup != state.pickup || next.dropOff != state.dropOff;
    if (!changed && !state.route.isEmpty) return;
    emit(next.copyWith(route: DrivingRoute.none));
    await _loadRoute();
  }

  /// Switching mode starts the new tab clean: errors show only after its own
  /// Continue.
  Future<void> setType(BookingType type) async {
    emit(state.copyWith(type: type, showErrors: false));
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
      emit(state.copyWith(route: DrivingRoute.none));
      return;
    }
    // A late answer (or failure) for a trip that changed meanwhile is ignored.
    bool outdated() =>
        isClosed ||
        state.type.isHourly ||
        state.pickup != pickup ||
        state.dropOff != dropOff;
    try {
      final route = await _maps.route(pickup.point, dropOff.point);
      if (!outdated()) emit(state.copyWith(route: route));
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
      if (!outdated()) emit(state.copyWith(route: DrivingRoute.none));
    }
  }
}
