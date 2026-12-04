import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/features/booking/data/models/booking_model.dart';
import 'package:customer_lux_enroute/features/trip_history/data/models/trip_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Trimmed `GET /api/booking` item (2026-12-04 response).
final Map<String, dynamic> _booking = {
  'bookingId': 'b1',
  'ticketId': '5SFA2WMJ',
  'note': '',
  'type': 'pickupDropOff',
  'scheduledEpoch': 1796387400,
  'bookedHours': 0,
  'payableAmount': 45,
  'estimatedAmount': 45,
  'estimatedAmountBreakdown': [
    {'type': 'airportBooking', 'isCalculated': true, 'amount': 10},
  ],
  'maskedCard': 'XXXX-XXXX-XXXX-4444',
  'cardScheme': 'mastercard',
  'isAirportBooking': true,
  'isMeetAndGreetService': true,
  'hasBoosterSeat': true,
  'airportTerminalDetails': 'Adg64',
  'flightNumber': 'AFF464',
  'meetAndGreetUserName': 'Test User',
  'status': 'scheduled',
  'sourceName': 'Pickup',
  'destName': 'Drop-off',
  'fareBreakdown': {
    'currency': 'usd',
    'trip': {
      'type': 'pickupDropOff',
      'isActual': false,
      'distanceMiles': 4.56,
      'durationMins': 16.98,
    },
    'charges': [
      {'key': 'airportBooking', 'label': 'Airport fee', 'amount': 10},
      {
        'key': 'distance',
        'label': 'Distance (4.56 mi x \$3.5/mi)',
        'amount': 15.96,
        'perUnitCharge': 3.5,
        'units': 4.56,
        'unit': 'mile',
      },
    ],
    'subtotal': 45,
    'minimumFare': 45,
    'minimumFareApplied': true,
    'discounts': <Object>[],
    'totalDiscount': 0,
    'total': 45,
  },
};

void main() {
  test('a booking maps to a trip with its extras, fare and card', () {
    final trip = TripModel.fromBooking(BookingModel.fromJson(_booking))!;

    expect(trip.ticketId, '5SFA2WMJ');
    expect(trip.bookedHours, isNull);
    expect(trip.airportPickup, isTrue);
    expect(trip.airportTerminal, 'Adg64');
    expect(trip.flightNumber, 'AFF464');
    expect(trip.meetAndGreetName, 'Test User');
    expect(trip.boosterSeat, isTrue);
    expect(trip.note, isNull);
    expect(trip.cardScheme, CardScheme.mastercard);
    expect(trip.fareDetails?.charges.map((c) => c.key), [
      'airportBooking',
      'distance',
    ]);
    expect(trip.fareDetails?.trip?.isActual, isFalse);
    expect(trip.fareTotal, 45);
  });

  test('the cache round-trips every trip field', () {
    final trip = TripModel.fromBooking(BookingModel.fromJson(_booking))!;
    expect(TripModel.fromJson(trip.toJson()), trip);
  });

  test('payment, refund and cancel statuses map and round-trip', () {
    final trip = TripModel.fromBooking(
      BookingModel.fromJson({
        ..._booking,
        'status': 'cancelled',
        'paymentStatus': 'captureSuccessfull',
        'transactionStatus': 'completed',
        'transactionStatusForTip': 'notPaid',
        'cancelledBy': 'system',
        'refundStatus': 'failed',
        'cancellationCharges': 12.5,
      }),
    )!;
    expect(trip.status, TripStatus.cancelled);
    expect(trip.paymentStatus, PaymentStatus.captured);
    expect(trip.transactionStatus, TransactionStatus.completed);
    expect(trip.tipStatus, TipStatus.notPaid);
    expect(trip.cancelledBy, CancelledBy.system);
    expect(trip.refundStatus, RefundStatus.feeCharged);
    expect(trip.cancellationCharges, 12.5);
    expect(TripModel.fromJson(trip.toJson()), trip);
  });

  test('a cancel response maps its fare, refund and hold release', () {
    // `POST /api/booking/cancel` (2026-12-04): the booking with `fareBreakdown`.
    final trip = TripModel.fromBooking(
      BookingModel.fromJson({
        ..._booking,
        'status': 'cancelled',
        'transactionStatus': 'completed',
        'refundStatus': 'refunded',
        'refundPercentage': 100,
        'refundAmount': 45,
        'cancellationCharges': 0,
        'voidOriginalHold': true,
        'fareBreakdown': const {
          'currency': 'usd',
          'charges': [
            {
              'key': 'cancellationCharges',
              'label': 'Cancellation charge (0% of \$45)',
              'amount': 0,
              'percentage': 0,
              'bookingAmount': 45,
              'note': '',
            },
          ],
          'subtotal': 0,
          'minimumFare': null,
          'minimumFareApplied': false,
          'discounts': <Object>[],
          'totalDiscount': 0,
          'total': 0,
        },
        'payableAmountBreakdown': const [
          {
            'type': 'cancellationCharges',
            'isCalculated': true,
            'amount': 0,
            'totalAmount': 45,
            'cancellationChargesPercentage': 0,
            'unit': 'percentage',
          },
        ],
      }),
    )!;
    expect(trip.status, TripStatus.cancelled);
    final fee = trip.fareDetails!.charges.single;
    expect(fee.key, FareComponentType.cancellationCharges.name);
    expect(fee.bookingAmount, 45);
    expect(fee.percentage, 0);
    expect(trip.fareDetails!.total, 0);
    expect(TripModel.fromJson(trip.toJson()), trip);
    expect(trip.refundStatus, RefundStatus.refunded);
    expect(trip.refundAmount, 45);
    expect(trip.holdReleased, isTrue);
  });
}
