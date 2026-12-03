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
    expect(b.payment.paymentStatus, 'hold');
    expect(b.vehicle?.id, 'v1');
    expect(b.cancellation.cancelledAt, isNull);
    expect(b.cancellation.refundStatus, 'noRefund');
    expect(b.sourceLocation?.latitude, 30.7);
    expect(b.dispatch.driverStatus, DriverStatus.assignmentPending);
    expect(b.dispatch.dispatchStatus, DispatchStatus.none);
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
    });
    expect(b.fare.estimatedTimeTakenSecs, 591);
    final line = b.fare.estimatedBreakdown.single;
    expect(line.perUnitCharge, 10);
    expect(line.consumedUnits, 843.24);
    expect(line.unit, 'mile');
    expect(b.dispatch.dispatchStatus, DispatchStatus.exhausted);
    expect(b.cancellation.cancelledBy, 'system');
    expect(b.rider?.id, 'u1');
    expect(b.rider?.firstName, 'Test User');
    expect(b.rider?.profilePicUrl, 'https://example.com/p.jpg');
    expect(b.driverDetails, isEmpty);
    expect(b.conversationId, '.u1');
  });
}
