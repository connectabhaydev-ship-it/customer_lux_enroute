import 'package:dartz/dartz.dart' show Either;
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/use_cases/booking_use_case.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_history_state.dart';

/// Upcoming and past trips, cached so the tab opens with the last data, then
/// refreshed silently from `GET /api/booking` (upcoming =
/// `presentAndFuture`, past = `past`; first page each).
class TripHistoryCubit extends HydratedCubit<TripHistoryState> {
  TripHistoryCubit({
    required BookingUseCase bookingUseCase,
    TripHistoryState? initialState,
  }) : _bookings = bookingUseCase,
       super(initialState ?? const TripHistoryState());

  final BookingUseCase _bookings;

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
