import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'fare_breakdown_item.dart';
import 'fare_details.dart';

/// A booking's money and metering: the estimate made at booking, the
/// payable fare after the ride, waiting, extras and the tip.
@immutable
class BookingFare extends Equatable {
  const BookingFare({
    this.estimatedAmount,
    this.estimatedTimeTakenSecs,
    this.estimatedMilesCovered,
    this.estimatedBreakdown = const [],
    this.payableAmount,
    this.totalPayableAmount,
    this.payableBreakdown = const [],
    this.timeTaken,
    this.milesCovered,
    this.bookedHours,
    this.includedMiles,
    this.extendedHoursHistory = const [],
    this.meetAndGreetCharges,
    this.waitingCharges,
    this.payableSecondsWaited,
    this.freeWaitingMins,
    this.waitingTimeStartAt,
    this.waitingStartFcmSent = false,
    this.tipForDriver,
    this.isTipIncluded = false,
    this.amountDue,
    this.details,
    this.estimatedDetails,
  });

  /// Held on the card at booking (`estimatedAmount`).
  final num? estimatedAmount;
  final num? estimatedTimeTakenSecs;
  final num? estimatedMilesCovered;
  final List<FareBreakdownItem> estimatedBreakdown;

  /// Charged after the ride (`payableAmount`, `totalPayableAmount`).
  final num? payableAmount;
  final num? totalPayableAmount;
  final List<FareBreakdownItem> payableBreakdown;

  /// Actual trip time and distance, once the ride ends.
  final num? timeTaken;
  final num? milesCovered;

  /// Hourly rides: hours booked and any extensions (shape not documented).
  final num? bookedHours;

  /// Hourly rides: miles included for the booked hours (0 for pickup /
  /// drop-off; updated when hours are extended). Display only.
  final num? includedMiles;
  final List<Map<String, dynamic>> extendedHoursHistory;

  final num? meetAndGreetCharges;
  final num? waitingCharges;
  final num? payableSecondsWaited;
  final num? freeWaitingMins;
  final DateTime? waitingTimeStartAt;
  final bool waitingStartFcmSent;

  final num? tipForDriver;
  final bool isTipIncluded;

  /// `amountDue`: not in the API doc, so not shown.
  final num? amountDue;

  /// The itemised fare (`fareBreakdown`); null when not sent.
  final FareDetails? details;

  /// The itemised estimate (`estimatedFareBreakdown`, same shape as
  /// [details]); null when not sent.
  final FareDetails? estimatedDetails;

  @override
  List<Object?> get props => [
    estimatedAmount,
    estimatedTimeTakenSecs,
    estimatedMilesCovered,
    estimatedBreakdown,
    payableAmount,
    totalPayableAmount,
    payableBreakdown,
    timeTaken,
    milesCovered,
    bookedHours,
    includedMiles,
    extendedHoursHistory,
    meetAndGreetCharges,
    waitingCharges,
    payableSecondsWaited,
    freeWaitingMins,
    waitingTimeStartAt,
    waitingStartFcmSent,
    tipForDriver,
    isTipIncluded,
    amountDue,
    details,
    estimatedDetails,
  ];
}
