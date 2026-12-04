import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/network.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../../booking/domain/use_cases/booking_use_case.dart';
import 'cancel_trip_state.dart';

/// Cancel Ride: `GET /api/booking/cancel` (charges preview, shown as the
/// server words it), then `POST /api/booking/cancel`. The cancelled booking
/// is published on [BookingUpdatesUseCase], so Trip History moves it from
/// Upcoming to the top of Past without reloading.
// cache: off — the charges depend on the time left before pickup
class CancelTripCubit extends Cubit<CancelTripState> {
  CancelTripCubit({
    required BookingUseCase bookingUseCase,
    required BookingUpdatesUseCase bookingUpdates,
  }) : _bookings = bookingUseCase,
       _updates = bookingUpdates,
       super(const CancelTripState());

  final BookingUseCase _bookings;
  final BookingUpdatesUseCase _updates;

  /// Loads the preview; on failure the screen keeps its own wording.
  Future<void> loadQuote(String bookingId) async {
    emit(state.copyWith(quoteStatus: ApiStatus.loading));
    final result = await _bookings.getCancellationQuote(bookingId);
    if (isClosed) return;
    result.fold(
      (e) {
        AppLogger.warning('Cancellation preview failed', tag: _tag, error: e);
        emit(state.copyWith(quoteStatus: ApiStatus.error));
      },
      (quote) =>
          emit(state.copyWith(quote: quote, quoteStatus: ApiStatus.success)),
    );
  }

  Future<void> cancel(String bookingId) async {
    if (state.cancelStatus.isLoading) return;
    emit(state.copyWith(cancelStatus: ApiStatus.loading, clearError: true));
    final result = await _bookings.cancelBooking(bookingId);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          cancelStatus: ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
      ),
      (result) {
        _updates.publish(result.booking);
        emit(
          state.copyWith(
            cancelStatus: ApiStatus.success,
            booking: result.booking,
            successMessage: result.message,
          ),
        );
      },
    );
  }

  static const String _tag = 'CancelTrip';
}
