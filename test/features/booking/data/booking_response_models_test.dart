import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/features/booking/data/models/booking_model.dart';
import 'package:customer_lux_enroute/features/booking/data/models/fare_estimate_model.dart';
import 'package:customer_lux_enroute/features/booking/data/models/vehicle_option_model.dart';
import 'package:customer_lux_enroute/features/profile/data/models/card_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every field of the API's sample responses is parsed.
void main() {
  const vehicleJson = <String, dynamic>{
    'vehicleType': 'sedan',
    'vehicleName': 'Executive Sedan',
    'vehicleImage': 'https://example.com/sedan.png',
    'passengerCapacity': '3',
    'luggageCapacity': '3',
    'mode': ['hourly', 'pickupDropOff'],
    'basePrice': 0,
    'hourlyPrice': 45,
    'minBookingHours': 2,
    'tag': 'Most popular',
    'additionalHourlyPrice': 65,
    'hourlyBookingDetails': 'Minimum 2 hours.',
    'pickDropPerMileCharge': 3.5,
    'pickDropPerMinuteCharge': 0.75,
    'pickDropMinCharge': 45,
    'freeWaitingMins': 15,
    'sortOrder': 1,
    'waitingChargesPerMin': 1,
    'status': 'active',
    'creationDate': '2026-12-03T10:52:20.580Z',
    'insertDate': 1796295141,
    'vehicleId': 'v1',
  };

  const breakdown = [
    {'type': 'airportBooking', 'isCalculated': true, 'amount': 10},
    {
      'type': 'pickDropMinimum',
      'isCalculated': false,
      'amount': 120,
      'timeTakenMins': 6.15,
      'milesCovered': 1.19,
    },
  ];

  test('vehicle: all fields, and the cached form round-trips', () {
    final v = VehicleOptionModel.fromJson(vehicleJson);
    expect(v.type, VehicleType.sedan);
    expect(v.passengerCapacity, 3);
    expect(v.tagline, 'Most popular');
    expect(v.modes, [BookingType.pointToPoint, BookingType.hourly]);
    expect(v.pickDropPerMinuteCharge, 0.75);
    expect(v.sortOrder, 1);
    expect(v.status, 'active');
    expect(v.createdAt, isNotNull);
    expect(v.insertedAt, isNotNull);
    expect(VehicleOptionModel.fromJson(v.toJson()), v);
  });

  test('fare estimate: amount, breakdown and discount', () {
    final e = FareEstimateModel.fromJson({
      'amount': 120,
      'amountBreakdown': breakdown,
      'totalDiscount': 0,
    })!;
    expect(e.amount, 120);
    expect(e.breakdown.first.type, FareComponentType.airportBooking);
    expect(e.breakdown.last.isCalculated, isFalse);
    expect(e.breakdown.last.milesCovered, 1.19);
    expect(e.totalDiscount, 0);
    expect(e.details, isNull);
  });

  test('fare estimate: itemised fareBreakdown', () {
    final d = FareEstimateModel.fromJson({
      'amount': 120,
      'amountBreakdown': breakdown,
      'totalDiscount': 0,
      'fareBreakdown': {
        'currency': 'usd',
        'vehicle': {
          'vehicleId': 'v1',
          'vehicleType': 'firstClass',
          'vehicleName': 'First Class',
        },
        'trip': {
          'type': 'pickupDropOff',
          'distanceMiles': 2.52,
          'durationMins': 9.7,
        },
        'charges': [
          {'key': 'airportBooking', 'label': 'Airport fee', 'amount': 10},
          {
            'key': 'meetAndGreetService',
            'label': 'Meet & Greet service',
            'amount': 0,
            'note': 'Included with First Class',
          },
          {
            'key': 'distance',
            'label': 'Distance (2.52 mi x \$7/mi)',
            'amount': 17.64,
            'perUnitCharge': 7,
            'units': 2.52,
            'unit': 'mile',
          },
          {'key': 'noLabel', 'amount': 1},
        ],
        'subtotal': 120,
        'minimumFare': 120,
        'minimumFareApplied': true,
        'discounts': <Object>[],
        'totalDiscount': 0,
        'total': 120,
      },
    })!.details!;
    expect(d.currency, 'usd');
    expect(d.vehicle?.type, VehicleType.firstClass);
    expect(d.vehicle?.name, 'First Class');
    expect(d.trip?.type, BookingType.pointToPoint);
    expect(d.trip?.distanceMiles, 2.52);
    expect(d.charges, hasLength(3));
    expect(d.charges[1].note, 'Included with First Class');
    expect(d.charges[2].perUnitCharge, 7);
    expect(d.charges[2].units, 2.52);
    expect(d.charges[2].unit, 'mile');
    expect(d.subtotal, 120);
    expect(d.minimumFare, 120);
    expect(d.minimumFareApplied, isTrue);
    expect(d.discounts, isEmpty);
    expect(d.total, 120);
  });

  test('card: all fields', () {
    final c = CardModel.fromJson(const {
      'nameOnCard': 'Test User',
      'cardScheme': 'visa',
      'cardType': 'credit',
      'expiryMonth': 12,
      'expiryYear': 2030,
      'maskedCard': '**** **** **** 4242',
      'isDefault': true,
      'insertDate': 1796280663,
      'creationDate': '2026-12-03T06:51:03.305Z',
      'userId': 'u1',
      'stripeCustomerId': 'cus_1',
      'paymentMethodId': 'pm_1',
      'status': 'active',
      'cardId': 'c1',
    });
    expect(c.isDefault, isTrue);
    expect(c.stripeCustomerId, 'cus_1');
    expect(c.paymentMethodId, 'pm_1');
    expect(c.status, 'active');
    expect(c.insertedAt, isNotNull);
    expect(c.copyWith(isDefault: false).paymentMethodId, 'pm_1');
  });

  test('booking: all parts', () {
    final b = BookingModel.fromJson(const {
      'bookingId': 'b1',
      'ticketId': '61K6XKAZ',
      'type': 'pickupDropOff',
      'status': 'scheduled',
      'note': '',
      'scheduledEpoch': 1796306400,
      'rideStartEpoch': 0,
      'estimatedAmount': 100,
      'estimatedTimeTaken': 369,
      'estimatedAmountBreakdown': breakdown,
      'payableAmountBreakdown': breakdown,
      'freeWaitingMins': 60,
      'cardId': 'c1',
      'maskedCard': '4242',
      'cardScheme': 'visa',
      'expiryMonth': '12',
      'expiryYear': '30',
      'paymentStatus': 'hold',
      'vehicleDetails': {'_id': 'v1', 'vehicleName': 'wrangler'},
      'isAirportBooking': true,
      'flightNumber': 'ASF456',
      'refundStatus': 'noRefund',
      'cancellationTime': 0,
      'sourceName': 'Pickup',
      'sourceLocation': {'lat': 30.7, 'lng': 76.6},
      'destLocation': {'lat': 30.8, 'lng': 76.7},
      'driverStatus': 'assignmentPending',
      'dispatchStatus': 'none',
      'dispatchOfferedDriverIds': <String>[],
      'couponDetails': <String, dynamic>{},
      'creationDate': '2026-12-03T11:15:06.570Z',
    });
    expect(b.id, 'b1');
    expect(b.ticketId, '61K6XKAZ');
    expect(b.type, BookingType.pointToPoint);
    expect(b.status, BookingStatus.scheduled);
    expect(b.note, isNull);
    expect(b.scheduledAt, isNotNull);
    expect(b.rideStartAt, isNull);
    expect(b.fare.estimatedAmount, 100);
    expect(b.fare.estimatedBreakdown, hasLength(2));
    expect(b.payment.expiryYear, 30);
    expect(b.payment.cardScheme, CardScheme.visa);
    expect(b.payment.paymentStatus, PaymentStatus.hold);
    expect(b.vehicle?.id, 'v1');
    expect(b.cancellation.cancelledAt, isNull);
    expect(b.cancellation.refundStatus, RefundStatus.noRefund);
    expect(b.sourceLocation?.latitude, 30.7);
    expect(b.dispatch.driverStatus, DriverStatus.assignmentPending);
    expect(b.dispatch.dispatchStatus, DispatchStatus.none);
  });

  test('BookingModel reads the POST /api/booking response (sample)', () {
    const line = {
      'type': 'pickDropMinimum',
      'isCalculated': false,
      'amount': 120,
      'timeTakenMins': 11.92,
      'milesCovered': 2.79,
    };
    final b = BookingModel.fromJson(const {
      '_id': 'b3',
      'bookingId': 'b3',
      'userId': 'u1',
      'note': 'Gate 2',
      'type': 'pickupDropOff',
      'status': 'scheduled',
      'scheduledEpoch': 1796376600,
      'payableAmount': 120,
      'totalPayableAmount': 0,
      'estimatedAmount': 120,
      'estimatedTimeTaken': 715,
      'estimatedMilesCovered': 2.79,
      'payableAmountBreakdown': [line],
      'estimatedAmountBreakdown': [line],
      'freeWaitingMins': 15,
      'cardId': 'c1',
      'maskedCard': '4444',
      'cardScheme': 'mastercard',
      'nameOnCard': 'Test User',
      'expiryMonth': '12',
      'expiryYear': '2030',
      'paymentMethodId': 'pm_1',
      'servicePaymentId': 'pi_1',
      'paymentStatus': 'hold',
      'transactionStatus': 'pending',
      'transactionStatusForTip': 'pending',
      'cancelledBy': '',
      'hasBoosterSeat': true,
      'vehicleId': 'v1',
      'vehicleDetails': {
        '_id': 'v1',
        'vehicleType': 'firstClass',
        'vehicleName': 'First Class',
        'mode': ['hourly', 'pickupDropOff'],
        'pickDropMinCharge': 120,
      },
      'destLocation': {'lat': 30.69, 'lng': 76.7},
      'driverStatus': 'assignmentPending',
      'dispatchStatus': 'none',
      'insertDate': 1796368243,
      'fareBreakdown': {
        'currency': 'usd',
        'vehicle': {
          'vehicleId': 'v1',
          'vehicleType': 'firstClass',
          'vehicleName': 'First Class',
        },
        'trip': {
          'type': 'pickupDropOff',
          'isActual': false,
          'distanceMiles': 2.79,
          'durationMins': 11.92,
        },
        'charges': [
          {'key': 'baseFare', 'label': 'Base fare', 'amount': 0, 'note': ''},
          {
            'key': 'distance',
            'label': 'Distance',
            'amount': 19.53,
            'perUnitCharge': 7,
            'units': 2.79,
            'unit': 'mile',
            'note': '',
          },
        ],
        'subtotal': 120,
        'minimumFare': 120,
        'minimumFareApplied': true,
        'discounts': <Map<String, dynamic>>[],
        'totalDiscount': 0,
        'total': 120,
      },
    });
    expect(b.id, 'b3');
    expect(b.note, 'Gate 2');
    expect(b.hasBoosterSeat, isTrue);
    expect(b.destLocation?.latitude, 30.69);
    expect(b.insertedAt, isNotNull);
    expect(b.fare.payableAmount, 120);
    expect(b.fare.totalPayableAmount, 0);
    expect(b.fare.estimatedMilesCovered, 2.79);
    final item = b.fare.payableBreakdown.single;
    expect(item.type, FareComponentType.pickDropMinimum);
    expect(item.timeTakenMins, 11.92);
    expect(item.milesCovered, 2.79);
    expect(b.payment.cardScheme, CardScheme.mastercard);
    expect(b.payment.nameOnCard, 'Test User');
    expect(b.payment.expiryMonth, 12);
    expect(b.payment.expiryYear, 2030);
    expect(b.payment.servicePaymentId, 'pi_1');
    expect(b.payment.transactionStatusForTip, TipStatus.pending);
    expect(b.payment.transactionStatus, TransactionStatus.pending);
    expect(b.cancellation.cancelledBy, isNull);
    expect(b.vehicle?.type, VehicleType.firstClass);
    final details = b.fare.details!;
    expect(details.total, 120);
    expect(details.minimumFareApplied, isTrue);
    expect(details.trip?.isActual, isFalse);
    expect(details.vehicle?.type, VehicleType.firstClass);
    expect(details.charges.last.perUnitCharge, 7);
    expect(details.charges.last.unit, 'mile');
  });

  test('BookingModel reads a booking list item (sample)', () {
    final b = BookingModel.fromJson(const {
      'bookingId': 'b2',
      'status': 'cancelled',
      'estimatedTimeTaken': 591,
      'estimatedMilesCovered': 1.94,
      'estimatedAmountBreakdown': [
        {
          'type': 'pickDropDistance',
          'isCalculated': true,
          'amount': 8432.4,
          'perUnitCharge': 10,
          'consumedUnits': 843.24,
          'unit': 'mile',
        },
      ],
      'dispatchStatus': 'exhausted',
      'cancelledBy': 'system',
      'refundStatus': 'refunded',
      'userDetails': {
        '_id': 'u1',
        'firstName': 'Test User',
        'mobile': '+12024243242',
        'email': 'test@example.com',
        'profilePic': 'https://example.com/p.jpg',
        'userId': 'u1',
        'avgRating': 0,
      },
      'driverDetails': <String, dynamic>{},
      'ratingByDriver': <String, dynamic>{},
      'ratingByUser': <String, dynamic>{},
      'conversationId': '.u1',
      'unreadChatCount': 3,
      'driverReleaseHistory': [
        {'driverId': 'd1'},
      ],
    });
    expect(b.fare.estimatedTimeTakenSecs, 591);
    final line = b.fare.estimatedBreakdown.single;
    expect(line.perUnitCharge, 10);
    expect(line.consumedUnits, 843.24);
    expect(line.unit, 'mile');
    expect(b.dispatch.dispatchStatus, DispatchStatus.exhausted);
    expect(b.cancellation.cancelledBy, CancelledBy.system);
    expect(b.cancellation.refundStatus, RefundStatus.refunded);
    expect(b.rider?.id, 'u1');
    expect(b.rider?.firstName, 'Test User');
    expect(b.rider?.profilePicUrl, 'https://example.com/p.jpg');
    expect(b.driver, isNull);
    expect((b.ratingByDriver, b.ratingByUser), (null, null));
    expect(b.conversationId, '.u1');
    expect(b.unreadChatCount, 3);
    expect(b.driverReleaseHistory.single['driverId'], 'd1');
  });

  test('booking status enums: API spellings, missing and unknown', () {
    expect(PaymentStatus.fromApi('captureSuccessfull'), PaymentStatus.captured);
    expect(PaymentStatus.fromApi(null), isNull);
    expect(RefundStatus.fromApi('failed'), RefundStatus.feeCharged);
    expect(TipStatus.fromApi('notPaid'), TipStatus.notPaid);
    expect(TransactionStatus.fromApi('notPaid'), isNull);
    expect(TransactionStatus.fromApi('failure'), TransactionStatus.failure);
    expect(CancelledBy.fromApi(''), isNull);
    expect(CancelledBy.fromApi('something'), isNull);
  });
}
