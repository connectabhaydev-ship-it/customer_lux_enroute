import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../rating/domain/entities/ride_rating.dart';
import 'booking_cancellation.dart';
import 'booking_dispatch.dart';
import 'booking_driver.dart';
import 'booking_fare.dart';
import 'booking_payment.dart';
import 'booking_rider.dart';
import 'vehicle_option.dart';

/// A booking (`POST /api/booking` → `data.booking`, `GET /api/booking` →
/// `data.bookingList[]`). Money, payment,
/// cancellation and driver dispatch are grouped in their own parts.
@immutable
class BookingEntity extends Equatable {
  const BookingEntity({
    required this.id,
    this.ticketId,
    this.userId,
    this.type,
    this.status,
    this.note,
    this.scheduledAt,
    this.rideStartAt,
    this.rideEndAt,
    this.driverArrivedAt,
    this.vehicleBoarded = false,
    this.sourceName,
    this.sourceLocation,
    this.destName,
    this.destLocation,
    this.sourceDestHistory = const [],
    this.driverReleaseHistory = const [],
    this.isBookingRouteModify = false,
    this.isUpdated = false,
    this.isAirportBooking = false,
    this.isMeetAndGreetService = false,
    this.hasBoosterSeat = false,
    this.airportTerminalDetails,
    this.flightNumber,
    this.meetAndGreetUserName,
    this.vehicleId,
    this.vehicle,
    this.fare = const BookingFare(),
    this.payment = const BookingPayment(),
    this.cancellation = const BookingCancellation(),
    this.dispatch = const BookingDispatch(),
    this.driverRatingId,
    this.userRatingId,
    this.isRatingSkippedByUser = false,
    this.isOverdue = false,
    this.isRatingSkippedByDriver = false,
    this.isDefaultBooking = false,
    this.useReferralCode = false,
    this.referralCode,
    this.couponCode,
    this.couponId,
    this.couponDetails = const {},
    this.rider,
    this.driver,
    this.ratingByDriver,
    this.ratingByUser,
    this.conversationId,
    this.unreadChatCount = 0,
    this.createdAt,
    this.insertedAt,
    this.updatedAt,
  });

  /// `bookingId`: used for cancelling and the details screen.
  final String id;

  /// Short code shown to riders and support (`61K6XKAZ`).
  final String? ticketId;
  final String? userId;

  /// Null when the server sent an unknown value.
  final BookingType? type;
  final BookingStatus? status;
  final String? note;

  final DateTime? scheduledAt;
  final DateTime? rideStartAt;
  final DateTime? rideEndAt;
  final DateTime? driverArrivedAt;
  final bool vehicleBoarded;

  /// Pickup and drop-off (drop-off absent on hourly rides).
  final String? sourceName;
  final GeoPoint? sourceLocation;
  final String? destName;
  final GeoPoint? destLocation;

  /// Route changes (shape not documented).
  final List<Map<String, dynamic>> sourceDestHistory;

  /// Drivers who released this booking (shape not documented).
  final List<Map<String, dynamic>> driverReleaseHistory;
  final bool isBookingRouteModify;
  final bool isUpdated;

  /// Airport pickup extras.
  final bool isAirportBooking;
  final bool isMeetAndGreetService;
  final bool hasBoosterSeat;
  final String? airportTerminalDetails;
  final String? flightNumber;
  final String? meetAndGreetUserName;

  final String? vehicleId;

  /// `vehicleDetails`, with the pricing at booking time.
  final VehicleOption? vehicle;

  final BookingFare fare;
  final BookingPayment payment;
  final BookingCancellation cancellation;
  final BookingDispatch dispatch;

  final String? driverRatingId;
  final String? userRatingId;
  final bool isRatingSkippedByUser;

  /// Still `scheduled` 15+ minutes after pickup: the ride hasn't started.
  final bool isOverdue;
  final bool isRatingSkippedByDriver;
  final bool isDefaultBooking;

  final bool useReferralCode;
  final String? referralCode;
  final String? couponCode;
  final String? couponId;

  /// Shape not documented; empty without a coupon.
  final Map<String, dynamic> couponDetails;

  /// `userDetails` (booking list).
  final BookingRider? rider;

  /// The assigned driver (`driverDetails`); null until one is assigned.
  final BookingDriver? driver;

  /// The driver's rating of the rider and the rider's of the driver; null
  /// until rated.
  final RideRating? ratingByDriver;
  final RideRating? ratingByUser;

  /// Chat between rider and driver.
  final String? conversationId;

  /// Chat messages the rider hasn't read yet.
  final int unreadChatCount;

  /// `creationDate` and `insertDate`.
  final DateTime? createdAt;
  final DateTime? insertedAt;

  /// `updatedAt`: when the booking was last changed.
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    ticketId,
    userId,
    type,
    status,
    note,
    scheduledAt,
    rideStartAt,
    rideEndAt,
    driverArrivedAt,
    vehicleBoarded,
    sourceName,
    sourceLocation,
    destName,
    destLocation,
    sourceDestHistory,
    driverReleaseHistory,
    isBookingRouteModify,
    isUpdated,
    isAirportBooking,
    isMeetAndGreetService,
    hasBoosterSeat,
    airportTerminalDetails,
    flightNumber,
    meetAndGreetUserName,
    vehicleId,
    vehicle,
    fare,
    payment,
    cancellation,
    dispatch,
    driverRatingId,
    userRatingId,
    isRatingSkippedByUser,
    isOverdue,
    isRatingSkippedByDriver,
    isDefaultBooking,
    useReferralCode,
    referralCode,
    couponCode,
    couponId,
    couponDetails,
    rider,
    driver,
    ratingByDriver,
    ratingByUser,
    conversationId,
    unreadChatCount,
    createdAt,
    insertedAt,
    updatedAt,
  ];
}
