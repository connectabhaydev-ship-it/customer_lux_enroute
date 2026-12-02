import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../domain/entities/trip_entity.dart';
import '../../presentation/bloc/trip_history_state.dart';

// TODO(trips): remove this file (and its use in TripHistoryCubit) once the trips API is wired.
/// Sample trips to see the Trip History cards before the API exists.
/// Used in debug builds only.
@immutable
abstract final class FakeTrips {
  const FakeTrips._();

  static TripEntity _trip(String id, TripStatus status, int dayOffset) =>
      TripEntity(
        id: id,
        vehicleType: 'Sedan',
        durationMinutes: 12,
        distanceKm: 4.6,
        fare: 80,
        currencyCode: 'USD',
        pickupAddress: 'John F. Kennedy Airport · Terminal 4',
        dropOffAddress: '24W, 24th Street, New York',
        scheduledAt: DateTime(2026, 10, 13 + dayOffset, 9),
        status: status,
        amountPaid: status == TripStatus.completed ? 70.99 : null,
      );

  static TripHistoryState get state => TripHistoryState(
    upcoming: [
      _trip('fake-upcoming-1', TripStatus.driverPending, 0),
      _trip('fake-upcoming-2', TripStatus.driverAssigned, 1),
    ],
    past: [
      _trip('fake-past-1', TripStatus.cancelled, -2),
      _trip('fake-past-2', TripStatus.completed, -3),
    ],
  );
}
