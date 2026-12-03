import 'package:meta/meta.dart';

import '../../../../../core/services/location_service/geo_point.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/booking_draft.dart';
import '../../../domain/entities/create_booking_params.dart';

/// Request bodies of `POST /api/vehicle/summary` and `POST /api/booking`,
/// built from a [BookingDraft]. Coupons and referral discounts are not
/// offered yet, so neither is sent (`useReferralCode: false`).
@immutable
abstract final class BookingRequestModel {
  const BookingRequestModel._();

  /// `POST /api/vehicle/summary`: the trip to price.
  static Map<String, dynamic> summary(BookingDraft draft) {
    final airport = draft.airportPickup;
    return {
      'type': draft.type.apiKey,
      if (draft.type.isHourly) 'bookedHours': draft.bookedHours,
      'isAirportBooking': airport,
      'isMeetAndGreetService': airport && draft.meetAndGreet,
      'sourceLocation': _location(draft.pickup.point),
      if (!draft.type.isHourly && draft.dropOff != null)
        'destLocation': _location(draft.dropOff!.point),
      'scheduledEpoch': JsonUtils.toEpochSeconds(draft.scheduledAt),
      'useReferralCode': false,
    };
  }

  /// `POST /api/booking`: the [estimate] body plus the card.
  static Map<String, dynamic> create(CreateBookingParams params) => {
    ...estimate(params.draft, params.vehicleId),
    'cardId': params.cardId,
  };

  /// `POST /api/booking/calculate/estimated/amount`: the trip on one
  /// vehicle, with names and extras (`cardId` is optional, so not sent).
  static Map<String, dynamic> estimate(BookingDraft draft, String vehicleId) {
    final dropOff = draft.type.isHourly ? null : draft.dropOff;
    final (note, signName) = (draft.note.trim(), draft.meetAndGreetName.trim());
    return {
      ...summary(draft),
      'vehicleId': vehicleId,
      'sourceName': draft.pickup.label,
      if (dropOff != null) 'destName': dropOff.label,
      if (draft.airportPickup) ...{
        'airportTerminalDetails': draft.airportTerminal.trim(),
        'flightNumber': draft.flightNumber.trim(),
      },
      if (draft.airportPickup && draft.meetAndGreet && signName.isNotEmpty)
        'meetAndGreetUserName': signName,
      'hasBoosterSeat': draft.boosterSeat,
      if (note.isNotEmpty) 'note': note,
    };
  }

  static Map<String, double> _location(GeoPoint point) => {
    'lat': point.latitude,
    'lng': point.longitude,
  };
}
