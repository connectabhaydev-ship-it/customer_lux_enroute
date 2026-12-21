import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../rating/data/models/ride_rating_model.dart';
import '../../domain/entities/booking_cancellation.dart';
import '../../domain/entities/booking_dispatch.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/booking_fare.dart';
import '../../domain/entities/booking_payment.dart';
import '../../domain/entities/booking_rider.dart';
import 'booking_driver_model.dart';
import 'cancellation_breakdown_model.dart';
import 'fare_breakdown_item_model.dart';
import 'fare_details_model.dart';
import 'vehicle_option_model.dart';

/// `POST /api/booking` → `data.booking`, `GET /api/booking` →
/// `data.bookingList[]` and `POST /api/booking/cancel` → `data`. Not read: `sourceLocationPoint` /
/// `destLocationPoint` (GeoJSON copies of the locations) and Mongo's `__v`.
@immutable
class BookingModel extends BookingEntity {
  const BookingModel({
    required super.id,
    super.ticketId,
    super.userId,
    super.type,
    super.status,
    super.note,
    super.scheduledAt,
    super.rideStartAt,
    super.rideEndAt,
    super.driverArrivedAt,
    super.vehicleBoarded,
    super.sourceName,
    super.sourceLocation,
    super.destName,
    super.destLocation,
    super.sourceDestHistory,
    super.driverReleaseHistory,
    super.isBookingRouteModify,
    super.isUpdated,
    super.isAirportBooking,
    super.isMeetAndGreetService,
    super.hasBoosterSeat,
    super.airportTerminalDetails,
    super.flightNumber,
    super.meetAndGreetUserName,
    super.vehicleId,
    super.vehicle,
    super.fare,
    super.payment,
    super.cancellation,
    super.dispatch,
    super.driverRatingId,
    super.userRatingId,
    super.isRatingSkippedByUser,
    super.isOverdue,
    super.isRatingSkippedByDriver,
    super.isDefaultBooking,
    super.useReferralCode,
    super.referralCode,
    super.couponCode,
    super.couponId,
    super.couponDetails,
    super.rider,
    super.driver,
    super.ratingByDriver,
    super.ratingByUser,
    super.conversationId,
    super.unreadChatCount,
    super.createdAt,
    super.insertedAt,
    super.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final vehicle = JsonUtils.toMap(json['vehicleDetails']);
    return BookingModel(
      id: '${json['bookingId'] ?? json['_id'] ?? ''}',
      ticketId: JsonUtils.toText(json['ticketId']),
      userId: JsonUtils.toText(json['userId']),
      type: BookingType.fromApi(json['type'] as String?),
      status: BookingStatus.fromApi(json['status'] as String?),
      note: JsonUtils.toText(json['note']),
      scheduledAt: JsonUtils.fromEpochSeconds(json['scheduledEpoch']),
      rideStartAt: JsonUtils.fromEpochSeconds(json['rideStartEpoch']),
      rideEndAt: JsonUtils.fromEpochSeconds(json['rideEndEpoch']),
      driverArrivedAt: JsonUtils.fromEpochSeconds(json['driverArrivedAt']),
      vehicleBoarded: JsonUtils.toBool(json['vehicleBoarded']),
      sourceName: JsonUtils.toText(json['sourceName']),
      sourceLocation: GeoPoint.fromLatLng(json['sourceLocation']),
      destName: JsonUtils.toText(json['destName']),
      destLocation: GeoPoint.fromLatLng(json['destLocation']),
      sourceDestHistory: JsonUtils.toMapList(json['sourceDestHistory']),
      driverReleaseHistory: JsonUtils.toMapList(json['driverReleaseHistory']),
      isBookingRouteModify: JsonUtils.toBool(json['isBookingRouteModify']),
      isUpdated: JsonUtils.toBool(json['isUpdated']),
      isAirportBooking: JsonUtils.toBool(json['isAirportBooking']),
      isMeetAndGreetService: JsonUtils.toBool(json['isMeetAndGreetService']),
      hasBoosterSeat: JsonUtils.toBool(json['hasBoosterSeat']),
      airportTerminalDetails: JsonUtils.toText(json['airportTerminalDetails']),
      flightNumber: JsonUtils.toText(json['flightNumber']),
      meetAndGreetUserName: JsonUtils.toText(json['meetAndGreetUserName']),
      vehicleId: JsonUtils.toText(json['vehicleId']),
      vehicle: vehicle == null ? null : VehicleOptionModel.fromJson(vehicle),
      fare: _fare(json),
      payment: _payment(json),
      cancellation: _cancellation(json),
      dispatch: _dispatch(json),
      driverRatingId: JsonUtils.toText(json['driverRatingId']),
      userRatingId: JsonUtils.toText(json['userRatingId']),
      isRatingSkippedByUser: JsonUtils.toBool(json['isRatingSkippedByUser']),
      isOverdue: JsonUtils.toBool(json['isOverdue']),
      isRatingSkippedByDriver: JsonUtils.toBool(
        json['isRatingSkippedByDriver'],
      ),
      isDefaultBooking: JsonUtils.toBool(json['isDefaultBooking']),
      useReferralCode: JsonUtils.toBool(json['useReferralCode']),
      referralCode: JsonUtils.toText(json['referralCode']),
      couponCode: JsonUtils.toText(json['couponCode']),
      couponId: JsonUtils.toText(json['couponId']),
      couponDetails: JsonUtils.toMap(json['couponDetails']) ?? const {},
      rider: _rider(JsonUtils.toMap(json['userDetails'])),
      driver: BookingDriverModel.fromJson(json['driverDetails']),
      ratingByDriver: RideRatingModel.fromJson(json['ratingByDriver']),
      ratingByUser: RideRatingModel.fromJson(json['ratingByUser']),
      conversationId: JsonUtils.toText(json['conversationId']),
      unreadChatCount: JsonUtils.toInt(json['unreadChatCount']) ?? 0,
      createdAt: JsonUtils.toDate(json['creationDate']),
      insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
      updatedAt: JsonUtils.toDate(json['updatedAt']),
    );
  }

  /// Null when absent or empty.
  static BookingRider? _rider(Map<String, dynamic>? json) =>
      json == null || json.isEmpty
      ? null
      : BookingRider(
          id: JsonUtils.toText(json['userId']) ?? JsonUtils.toText(json['_id']),
          firstName: JsonUtils.toText(json['firstName']),
          mobile: JsonUtils.toText(json['mobile']),
          email: JsonUtils.toText(json['email']),
          profilePicUrl: JsonUtils.toText(json['profilePic']),
          avgRating: JsonUtils.toNum(json['avgRating']),
        );

  static BookingFare _fare(Map<String, dynamic> json) => BookingFare(
    estimatedAmount: JsonUtils.toNum(json['estimatedAmount']),
    estimatedTimeTakenSecs: JsonUtils.toNum(json['estimatedTimeTaken']),
    estimatedMilesCovered: JsonUtils.toNum(json['estimatedMilesCovered']),
    estimatedBreakdown: FareBreakdownItemModel.listFromJson(
      json['estimatedAmountBreakdown'],
    ),
    payableAmount: JsonUtils.toNum(json['payableAmount']),
    totalPayableAmount: JsonUtils.toNum(json['totalPayableAmount']),
    payableBreakdown: FareBreakdownItemModel.listFromJson(
      json['payableAmountBreakdown'],
    ),
    timeTaken: JsonUtils.toNum(json['timeTaken']),
    milesCovered: JsonUtils.toNum(json['milesCovered']),
    bookedHours: JsonUtils.toNum(json['bookedHours']),
    includedMiles: JsonUtils.toNum(json['includedMiles']),
    extendedHoursHistory: JsonUtils.toMapList(json['extendedHoursHistory']),
    meetAndGreetCharges: JsonUtils.toNum(json['meetAndGreetCharges']),
    waitingCharges: JsonUtils.toNum(json['waitingCharges']),
    payableSecondsWaited: JsonUtils.toNum(json['payableSecondsWaited']),
    freeWaitingMins: JsonUtils.toNum(json['freeWaitingMins']),
    waitingTimeStartAt: JsonUtils.fromEpochSeconds(json['waitingTimeStartAt']),
    waitingStartFcmSent: JsonUtils.toBool(json['waitingStartFcmSent']),
    tipForDriver: JsonUtils.toNum(json['tipForDriver']),
    isTipIncluded: JsonUtils.toBool(json['isTipIncluded']),
    amountDue: JsonUtils.toNum(json['amountDue']),
    details: FareDetailsModel.fromJson(json['fareBreakdown']),
    estimatedDetails: FareDetailsModel.fromJson(
      json['estimatedFareBreakdown'],
    ),
  );

  static BookingPayment _payment(Map<String, dynamic> json) => BookingPayment(
    cardId: JsonUtils.toText(json['cardId']),
    maskedCard: JsonUtils.toText(json['maskedCard']),
    cardScheme: CardScheme.fromName(json['cardScheme'] as String?),
    nameOnCard: JsonUtils.toText(json['nameOnCard']),
    expiryMonth: JsonUtils.toInt(json['expiryMonth']),
    expiryYear: JsonUtils.toInt(json['expiryYear']),
    paymentMethodId: JsonUtils.toText(json['paymentMethodId']),
    servicePaymentId: JsonUtils.toText(json['servicePaymentId']),
    stripeId: JsonUtils.toText(json['stripeId']),
    paymentStatus: PaymentStatus.fromApi(json['paymentStatus'] as String?),
    transactionStatus: TransactionStatus.fromApi(
      json['transactionStatus'] as String?,
    ),
    transactionStatusForTip: TipStatus.fromApi(
      json['transactionStatusForTip'] as String?,
    ),
    canRetryTip: JsonUtils.toBool(json['canRetryTip']),
    tipFailureReason: JsonUtils.toText(json['tipFailureReason']),
    initialCaptureSuccess: JsonUtils.toBool(json['initialCaptureSuccess']),
  );

  static BookingCancellation _cancellation(Map<String, dynamic> json) =>
      BookingCancellation(
        cancelledAt: JsonUtils.fromEpochSeconds(json['cancellationTime']),
        cancelledById: JsonUtils.toText(json['cancelledById']),
        cancelledBy: CancelledBy.fromApi(json['cancelledBy'] as String?),
        cancelledByName: JsonUtils.toText(json['cancelledByName']),
        reason: JsonUtils.toText(json['cancellationReason']),
        refundStatus: RefundStatus.fromApi(json['refundStatus'] as String?),
        refundPercentage: JsonUtils.toNum(json['refundPercentage']),
        refundAmount: JsonUtils.toNum(json['refundAmount']),
        chargesPercentage: JsonUtils.toNum(
          json['cancellationChargesPercentage'],
        ),
        charges: JsonUtils.toNum(json['cancellationCharges']),
        voidOriginalHold: JsonUtils.toBool(json['voidOriginalHold']),
        breakdown: CancellationBreakdownModel.fromJson(
          json['cancellationBreakdown'],
        ),
      );

  static BookingDispatch _dispatch(
    Map<String, dynamic> json,
  ) => BookingDispatch(
    driverId: JsonUtils.toText(json['driverId']),
    isDriverAllocated: JsonUtils.toBool(json['isDriverAllocated']),
    driverAllocatedAt: JsonUtils.fromEpochSeconds(json['driverAllocatedAt']),
    driverStatus: DriverStatus.fromApi(json['driverStatus'] as String?),
    driverStatusModifiedAt: JsonUtils.fromEpochSeconds(
      json['driverStatusModifiedOn'],
    ),
    driverAmount: JsonUtils.toNum(json['driverAmount']),
    driverPaymentId: JsonUtils.toText(json['driverPaymentId']),
    isReassignDriver: JsonUtils.toBool(json['isReassignDriver']),
    dispatchStatus: DispatchStatus.fromApi(json['dispatchStatus'] as String?),
    offerExpiresAt: JsonUtils.fromEpochSeconds(json['dispatchOfferExpiresAt']),
    offeredDriverIds: JsonUtils.toStringList(json['dispatchOfferedDriverIds']),
    rejectedDriverIds: JsonUtils.toStringList(
      json['dispatchRejectedDriverIds'],
    ),
    round: JsonUtils.toInt(json['dispatchRound']) ?? 0,
    nextRoundAt: JsonUtils.fromEpochSeconds(json['dispatchNextRoundAt']),
  );
}
