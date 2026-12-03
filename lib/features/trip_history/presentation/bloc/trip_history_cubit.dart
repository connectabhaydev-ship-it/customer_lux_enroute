import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../../booking/domain/use_cases/booking_use_case.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_history_state.dart';

/// Upcoming and past trips, cached so the tab opens with the last data, then
/// refreshed silently from `GET /api/booking` (upcoming =
/// `presentAndFuture`, past = `past`; first page each). A booking that
/// changes (push) is replaced in place from [BookingUpdatesUseCase], never by
/// reloading the lists.
class TripHistoryCubit extends HydratedCubit<TripHistoryState> {
  TripHistoryCubit({
    required BookingUseCase bookingUseCase,
    required BookingUpdatesUseCase bookingUpdates,
    TripHistoryState? initialState,
  }) : _bookings = bookingUseCase,
       super(initialState ?? const TripHistoryState()) {
    _updatesSub = bookingUpdates.updates.listen(_onBookingUpdated);
  }

  final BookingUseCase _bookings;
  late final StreamSubscription<BookingEntity> _updatesSub;

  /// Loads both lists in parallel: once when the tab is first opened, and
  /// silently on pull to refresh. Shown trips stay until the new ones arrive
  /// and on a failure (toast only).
  // TODO(trips): loading further pages.
  Future<void> load() async {
    if (state.apiStatus.isLoading) return;
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final (upcoming, past) = await (
      _page(BookingTimeFilter.presentAndFuture),
      _page(BookingTimeFilter.past),
    ).wait;
    if (isClosed) return;
    final error =
        upcoming.fold((e) => e, (_) => null) ??
        past.fold((e) => e, (_) => null);
    emit(
      state.copyWith(
        upcoming: upcoming.fold((_) => null, (trips) => trips),
        past: past.fold((_) => null, (trips) => trips),
        apiStatus: error == null ? ApiStatus.success : ApiStatus.error,
        errorMessage: error == null || error is RequestCancelledException
            ? null
            : error.toString(),
      ),
    );
  }

  Future<Either<Exception, List<TripEntity>>> _page(
    BookingTimeFilter time,
  ) async {
    final result = await _bookings.getBookings(
      time: time,
      offset: 0,
      limit: AppConstants.defaultPageSize,
    );
    return result.map(
      (page) => [
        for (final booking in page.bookings) ?TripModel.fromBooking(booking),
      ],
    );
  }

  /// Puts the changed trip where its status belongs: replaced in place in
  /// its list, else moved to the top of the other one (Upcoming ↔ Past). A
  /// trip not shown yet (e.g. just assigned) is added at the top.
  void _onBookingUpdated(BookingEntity booking) {
    final trip = TripModel.fromBooking(booking);
    if (trip == null || isClosed) return;
    final upcoming = [...state.upcoming]..removeWhere((t) => t.id == trip.id);
    final past = [...state.past]..removeWhere((t) => t.id == trip.id);
    final (from, into) = trip.status.isUpcoming
        ? (state.upcoming, upcoming)
        : (state.past, past);
    final index = from.indexWhere((t) => t.id == trip.id);
    into.insert(index < 0 ? 0 : index, trip);
    emit(state.copyWith(upcoming: upcoming, past: past));
  }

  @override
  Future<void> close() async {
    await _updatesSub.cancel();
    return super.close();
  }

  /// Restores the trips only (no status or error).
  @override
  TripHistoryState? fromJson(Map<String, dynamic> json) {
    try {
      List<TripModel> trips(String key) => [
        for (final item in json[key] as List? ?? const [])
          TripModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
      return TripHistoryState(upcoming: trips('upcoming'), past: trips('past'));
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(TripHistoryState state) => {
    'upcoming': [
      for (final t in state.upcoming) TripModel.fromEntity(t).toJson(),
    ],
    'past': [for (final t in state.past) TripModel.fromEntity(t).toJson()],
  };
}
