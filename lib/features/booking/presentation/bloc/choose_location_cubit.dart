import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/api_response/api_response.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/base_maps_service.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../../../core/services/maps_service/place_suggestion.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'choose_location_state.dart';

/// Choose Locations: place search (debounced), the chosen pickup / drop-off,
/// and recent destinations (drop-offs of booked rides, stored locally).
// cache: off — a one-off picker; recent destinations are stored locally
class ChooseLocationCubit extends Cubit<ChooseLocationState> {
  ChooseLocationCubit({
    required BaseMapsService mapsService,
    required BookingUseCase bookingUseCase,
  }) : _maps = mapsService,
       _bookings = bookingUseCase,
       super(const ChooseLocationState());

  final BaseMapsService _maps;
  final BookingUseCase _bookings;
  Timer? _debounce;

  static const String _tag = 'ChooseLocation';

  /// The places the screen opened with, then the recent destinations.
  Future<void> start({PlaceAddress? pickup, PlaceAddress? dropOff}) async {
    emit(state.copyWith(pickup: pickup, dropOff: dropOff));
    final recent = await _bookings.getRecentDropOffs();
    if (!isClosed) emit(state.copyWith(recent: recent));
  }

  /// Removes [place] from the recent destinations (on screen and stored).
  Future<void> removeRecent(PlaceAddress place) async {
    emit(state.copyWith(recent: [...state.recent.where((p) => p != place)]));
    await _bookings.removeRecentDropOff(place);
  }

  void setPlace(LocationField field, PlaceAddress place) => emit(
    field.isPickup
        ? state.copyWith(pickup: place, searching: false)
        : state.copyWith(dropOff: place, searching: false),
  );

  /// The customer typed [text] in [field]: that field's place is cleared and
  /// places are searched after a short pause.
  void query(LocationField field, String text, {GeoPoint? near}) {
    _debounce?.cancel();
    final query = text.trim();
    final searching = query.length >= AppConstants.placeSearchMinLength;
    emit(
      state
          .withoutPlace(pickup: field.isPickup)
          .copyWith(
            searching: searching,
            suggestions: searching ? null : const [],
            searchStatus: searching ? ApiStatus.loading : ApiStatus.initial,
          ),
    );
    if (!searching) return;
    _debounce = Timer(
      AppConstants.placeSearchDebounce,
      () => _search(query, near),
    );
  }

  Future<void> _search(String query, GeoPoint? near) async {
    try {
      final suggestions = await _maps.search(query, near: near);
      if (isClosed || !state.searching) return;
      emit(
        state.copyWith(
          suggestions: suggestions,
          searchStatus: ApiStatus.success,
        ),
      );
    } on Object catch (e, s) {
      AppLogger.warning(
        'Place search failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      if (!isClosed) {
        emit(
          state.copyWith(suggestions: const [], searchStatus: ApiStatus.error),
        );
      }
    }
  }

  /// Position and address of a [suggestion]; null if it can't be loaded.
  Future<PlaceAddress?> resolve(PlaceSuggestion suggestion) async {
    try {
      return await _maps.place(suggestion.placeId);
    } on Object catch (e, s) {
      AppLogger.warning(
        'Place details failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
