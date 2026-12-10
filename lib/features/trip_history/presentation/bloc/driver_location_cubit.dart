import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/utils/geo_utils.dart';

import '../../../booking/domain/entities/driver_location_fix.dart';
import '../../../booking/domain/use_cases/ride_tracking_use_case.dart';

/// The assigned driver's live position on Active Ride (MQTT, no polling).
/// Null until the first fix; the broker's retained fix arrives on
/// subscribe, so the car shows at once. Moves under
/// [TrackingConstants.jitterMeters] are GPS noise and are dropped; a fix
/// without a heading faces the way the car moved, and a stopped car keeps
/// its last heading.
// cache: off — a live position is stale on reopen; the retained fix comes back on subscribe.
class DriverLocationCubit extends Cubit<DriverLocationFix?> {
  DriverLocationCubit({required RideTrackingUseCase rideTracking})
    : _tracking = rideTracking,
      super(null);

  final RideTrackingUseCase _tracking;
  StreamSubscription<DriverLocationFix>? _fixes;
  String? _driverId;

  /// Follows [driverId] on [bookingId]'s ride (null: nobody, e.g. the
  /// driver dropped the ride). A new driver clears the old one's position.
  void follow(String? driverId, {required String bookingId}) {
    final id = (driverId?.isEmpty ?? true) ? null : driverId;
    if (id == _driverId) return;
    _driverId = id;
    unawaited(_fixes?.cancel());
    _fixes = null;
    if (state != null) emit(null);
    if (id == null) return;
    _fixes = _tracking.driverLocation(id, bookingId: bookingId).listen(_onFix);
  }

  void _onFix(DriverLocationFix fix) {
    if (isClosed) return;
    final last = state;
    if (last == null) return emit(fix);
    if (GeoUtils.distance(last.point, fix.point) <
        TrackingConstants.jitterMeters) {
      return;
    }
    emit(
      fix.withHeading(
        fix.isStopped
            ? null
            : fix.heading ?? GeoUtils.bearing(last.point, fix.point),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _fixes?.cancel();
    return super.close();
  }
}
