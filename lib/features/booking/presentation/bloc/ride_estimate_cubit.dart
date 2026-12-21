import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/maps_service.dart';
import '../../../trip_history/domain/entities/trip_entity.dart';

/// Ride Summary's fallback drive time and distance: when neither the fare
/// estimate nor the booking form's route gave them, the driving route is
/// fetched once here. [DrivingRoute.none] while unknown (the line hides).
// cache: off — derived from the booking draft, shown on one screen only
class RideEstimateCubit extends Cubit<DrivingRoute> {
  RideEstimateCubit({required BaseMapsService mapsService})
    : _maps = mapsService,
      super(DrivingRoute.none);

  final BaseMapsService _maps;

  static const _tag = 'RideEstimate';

  /// Fetches the route for [trip] when its time or distance is missing;
  /// hourly rides (no drop-off) have none. A failure keeps it hidden.
  /// Called again after the stops change: the old route is dropped first.
  Future<void> fillIn(TripEntity trip) async {
    if (!state.isEmpty) emit(DrivingRoute.none);
    final (from, to) = (trip.pickupPoint, trip.dropOffPoint);
    final known = trip.durationMinutes > 0 && trip.distanceMiles > 0;
    if (known || trip.isHourly || from == null || to == null) return;
    try {
      final route = await _maps.route(from, to);
      if (!isClosed) emit(route);
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
    }
  }
}
