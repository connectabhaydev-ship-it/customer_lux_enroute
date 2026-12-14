import '../../../../core/enums/enums.dart';
import '../../../trip_history/domain/entities/trip_entity.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/vehicle_option.dart';

/// The booking flow's trip as a [TripEntity], for the shared trip widgets
/// (Ride Summary) and the Cancel Ride page. [id] is empty before booking.
/// Time and distance are the app's driving-route estimate
/// ([BookingDraft.durationMinutes] / [BookingDraft.distanceMiles]).
TripEntity bookingTrip({
  required BookingDraft draft,
  required VehicleOption vehicle,
  String id = '',
}) => TripEntity(
  id: id,
  vehicleType: vehicle.name,
  vehicleImageUrl: vehicle.imageUrl,
  durationMinutes: draft.durationMinutes,
  distanceMiles: draft.distanceMiles,
  fare: vehicle.fare ?? 0,
  currencyCode: vehicle.currencyCode,
  pickupAddress: draft.pickup.label,
  dropOffAddress: draft.dropOff?.label ?? '',
  scheduledAt: draft.scheduledAt,
  status: TripStatus.driverPending,
  pickupPoint: draft.pickup.point,
  dropOffPoint: draft.dropOff?.point,
  bookedHours: draft.type.isHourly ? draft.bookedHours : null,
  airportPickup: draft.airportPickup,
  airportTerminal: draft.airportTerminal,
  flightNumber: draft.flightNumber,
  meetAndGreet: draft.airportPickup && draft.meetAndGreet,
  boosterSeat: draft.boosterSeat,
);
