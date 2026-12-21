import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/vehicle_option.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'ride_trip_state.dart';

/// Ride Summary's trip: starts with the stops and fare from Choose your
/// Ride; changing a stop, the time, the hours or a priced extra there re-estimates the
/// chosen vehicle's fare.
// cache: off — built from the route arguments of a booking (payment) flow
class RideTripCubit extends Cubit<RideTripState> {
  RideTripCubit({
    required BookingDraft draft,
    required VehicleOption vehicle,
    required BookingUseCase bookingUseCase,
  }) : _bookings = bookingUseCase,
       super(RideTripState(draft: draft, vehicle: vehicle));

  final BookingUseCase _bookings;

  /// New stops from Choose Location; unchanged stops do nothing.
  Future<void> changeStops(PlaceAddress pickup, PlaceAddress? dropOff) async {
    final draft = state.draft;
    if (pickup == draft.pickup && dropOff == draft.dropOff) return;
    emit(state.copyWith(draft: draft.withStops(pickup, dropOff)));
    await _estimate();
  }

  /// A new pickup date and time (priced by time): re-estimates the fare.
  Future<void> changeTime(DateTime at) async {
    if (at == state.draft.scheduledAt) return;
    emit(state.copyWith(draft: state.draft.copyWith(scheduledAt: at)));
    await _estimate();
  }

  /// New booked hours (Hourly): re-estimates the fare.
  Future<void> changeHours(num hours) async {
    if (hours == state.draft.bookedHours) return;
    emit(state.copyWith(draft: state.draft.copyWith(bookedHours: hours)));
    await _estimate();
  }

  /// Kids booster seat on or off (priced): re-estimates the fare.
  Future<void> setBoosterSeat(bool on) async {
    if (on == state.draft.boosterSeat) return;
    emit(state.copyWith(draft: state.draft.copyWith(boosterSeat: on)));
    await _estimate();
  }

  /// Meet & greet on or off (priced): re-estimates the fare.
  Future<void> setMeetAndGreet(bool on) async {
    if (on == state.draft.meetAndGreet) return;
    emit(state.copyWith(draft: state.draft.copyWith(meetAndGreet: on)));
    await _estimate();
  }

  /// New terminal and flight number; they don't change the fare.
  void setAirportDetails(String terminal, String flightNumber) => emit(
    state.copyWith(
      draft: state.draft.copyWith(
        airportTerminal: terminal,
        flightNumber: flightNumber,
      ),
    ),
  );

  /// Continue without a fare: explains it (shown on every tap) and
  /// estimates again.
  Future<void> fareUnavailable() async {
    emit(state.copyWith(clearError: true));
    emit(state.copyWith(errorMessage: appL10n.kFareUnavailable));
    if (!state.estimating) await _estimate();
  }

  Future<void> _estimate() async {
    final draft = state.draft;
    emit(state.copyWith(fareStatus: ApiStatus.loading, clearError: true));
    final result = await _bookings.estimateFare(draft, state.vehicle.id);
    // Trip changed again meanwhile: that newer estimate wins.
    if (isClosed || state.draft != draft) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          vehicle: state.vehicle.withEstimate(null),
          fareStatus: ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
      ),
      (estimate) => emit(
        state.copyWith(
          vehicle: state.vehicle.withEstimate(estimate),
          fareStatus: ApiStatus.success,
        ),
      ),
    );
  }
}
