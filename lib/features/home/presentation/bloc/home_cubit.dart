import 'dart:async';

import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/services/location_service/base_location_service.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/base_maps_service.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../../auth/domain/use_cases/auth_use_case.dart';
import '../../../booking/domain/use_cases/booking_use_case.dart';
import '../../data/models/saved_place_model.dart';
import 'home_state.dart';

/// Home tab: the user's first name (from the session), saved places
/// (cached so the tab opens with the last data) and recent destinations
/// (stored locally, kept in step with every booking and removal).
class HomeCubit extends HydratedCubit<HomeState> {
  HomeCubit({
    required AuthUseCase authUseCase,
    required BaseLocationService locationService,
    required BookingUseCase bookingUseCase,
    required BaseMapsService mapsService,
    HomeState? initialState,
  }) : _location = locationService,
       _bookings = bookingUseCase,
       _maps = mapsService,
       super(initialState ?? const HomeState()) {
    // The name comes from the session, never from the cache.
    emit(state.copyWith(firstName: _firstName(authUseCase)));
    _recentChanges = _bookings.recentDropOffChanges.listen(
      (recent) => emit(state.copyWith(recent: recent)),
    );
  }

  final BaseLocationService _location;
  final BookingUseCase _bookings;
  final BaseMapsService _maps;
  late final StreamSubscription<List<PlaceAddress>> _recentChanges;

  /// Reads the stored recent destinations (the tab's first open).
  Future<void> loadRecent() async {
    final recent = await _bookings.getRecentDropOffs();
    if (!isClosed) emit(state.copyWith(recent: recent));
  }

  /// Removes [place] from the recent destinations (Home updates from the
  /// change stream).
  Future<void> removeRecent(PlaceAddress place) =>
      _bookings.removeRecentDropOff(place);

  /// Centres the map on the customer once (asks for the location
  /// permission).
  Future<void> locate() async {
    if (state.location == null) await focus();
  }

  /// The map's focus button: reads the position again and moves the pin,
  /// then looks up its address for the pin's label (kept on failure).
  Future<GeoPoint?> focus() async {
    final point = await _location.currentLocation();
    if (point == null || isClosed) return point;
    emit(state.copyWith(location: point));
    unawaited(_lookUpAddress(point));
    return point;
  }

  Future<void> _lookUpAddress(GeoPoint point) async {
    try {
      final address = await _maps.addressAt(point);
      if (address != null && !isClosed && state.location == point) {
        emit(state.copyWith(address: address));
      }
    } on Object catch (e, s) {
      AppLogger.warning(
        'Address lookup failed',
        tag: 'Home',
        error: e,
        stackTrace: s,
      );
    }
  }

  static String _firstName(AuthUseCase authUseCase) {
    final name = authUseCase.currentUser?.fullName.trim() ?? '';
    return name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
  }

  // TODO(places): load saved places from the places API once it's available
  // (silent refresh: keep the shown places on failure).

  @override
  HomeState? fromJson(Map<String, dynamic> json) {
    try {
      final places = [
        for (final item in json['savedPlaces'] as List? ?? const [])
          SavedPlaceModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
      return HomeState(savedPlaces: places);
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(HomeState state) => {
    'savedPlaces': [
      for (final p in state.savedPlaces) SavedPlaceModel.fromEntity(p).toJson(),
    ],
  };

  @override
  Future<void> close() async {
    await _recentChanges.cancel();
    return super.close();
  }
}
