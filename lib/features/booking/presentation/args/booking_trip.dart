import '../../../../core/enums/enums.dart';
import '../../../trip_history/domain/entities/trip_entity.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/vehicle_option.dart';

/// The booking flow's trip as a [TripEntity], for the shared trip widgets
/// (Ride Summary) and the Cancel Ride page. [id] is empty before booking.
// TODO(booking): estimated duration and distance come from the Google Maps
// APIs (Directions / Distance Matrix) for pickup → drop-off; 0 until wired.
TripEntity bookingTrip({
  required BookingDraft draft,
  required VehicleOption vehicle,
  String id = '',
}) => TripEntity(
  id: id,
  vehicleType: vehicle.name,
  vehicleImageUrl: vehicle.imageUrl,
  durationMinutes: 0,
  distanceKm: 0,
  fare: vehicle.fare ?? 0,
  currencyCode: vehicle.currencyCode,
  pickupAddress: draft.pickup.label,
  dropOffAddress: draft.dropOff?.label ?? '',
  scheduledAt: draft.scheduledAt,
  status: TripStatus.driverPending,
);
