import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/booking/data/models/booking_window_model.dart';
import 'package:customer_lux_enroute/features/booking/data/models/request/booking_request_model.dart';
import 'package:customer_lux_enroute/features/booking/data/models/vehicle_option_model.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_draft.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/create_booking_params.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pickup = PlaceAddress(
    name: 'Times Square',
    address: 'New York',
    point: GeoPoint(40.758, -73.9855),
  );
  const dropOff = PlaceAddress(
    name: 'JFK Airport',
    address: '',
    point: GeoPoint(40.6413, -73.7781),
  );
  final at = DateTime.utc(2026, 1, 1);

  test('point-to-point create body follows the API doc', () {
    final body = BookingRequestModel.create(
      CreateBookingParams(
        draft: BookingDraft(
          type: BookingType.pointToPoint,
          pickup: pickup,
          dropOff: dropOff,
          scheduledAt: at,
          boosterSeat: true,
          airportPickup: true,
          airportTerminal: ' T4 ',
          flightNumber: 'AA123',
          meetAndGreet: true,
        ),
        vehicleId: 'v1',
        cardId: 'c1',
      ),
    );
    expect(body, {
      'type': 'pickupDropOff',
      'isAirportBooking': true,
      'isMeetAndGreetService': true,
      'sourceLocation': {'lat': 40.758, 'lng': -73.9855},
      'destLocation': {'lat': 40.6413, 'lng': -73.7781},
      'scheduledEpoch': 1767225600,
      'useReferralCode': false,
      'vehicleId': 'v1',
      'cardId': 'c1',
      'sourceName': 'Times Square, New York',
      'destName': 'JFK Airport',
      'airportTerminalDetails': 'T4',
      'flightNumber': 'AA123',
      'hasBoosterSeat': true,
    });
  });

  test('hourly summary body has hours and no destination', () {
    final body = BookingRequestModel.summary(
      BookingDraft(
        type: BookingType.hourly,
        pickup: pickup,
        dropOff: dropOff,
        bookedHours: 2,
        scheduledAt: at,
      ),
    );
    expect(body['type'], 'hourly');
    expect(body['bookedHours'], 2);
    expect(body.containsKey('destLocation'), isFalse);
    expect(body['isMeetAndGreetService'], isFalse);
  });

  test('a vehicle is offered only for its modes and minimum hours', () {
    final vehicle = VehicleOptionModel.fromJson(const {
      'vehicleId': 'v1',
      'vehicleName': 'Business Sedan',
      'mode': ['hourly'],
      'minBookingHours': 3,
      'price': 95,
    });
    expect(vehicle.id, 'v1');
    expect(vehicle.fare, isNull);
    expect(vehicle.offers(BookingType.pointToPoint), isFalse);
    expect(vehicle.offers(BookingType.hourly, hours: 2), isFalse);
    expect(vehicle.offers(BookingType.hourly, hours: 3), isTrue);
  });

  test('vehicle summary item (sample response)', () {
    final vehicle = VehicleOptionModel.fromJson(const {
      'vehicleImage': 'https://media.example.com/suv.jpg',
      'mode': ['hourly', 'pickupDropOff'],
      'basePrice': 50,
      'hourlyPrice': 100,
      'minBookingHours': 10,
      'vehicleName': 'wrangler',
      'vehicleType': 'suv',
      'vehicleId': '6ab510e704688ada15a6bd97',
    });
    expect(vehicle.id, '6ab510e704688ada15a6bd97');
    expect(vehicle.name, 'wrangler');
    expect(vehicle.imageUrl, 'https://media.example.com/suv.jpg');
    expect(vehicle.fare, isNull);
    expect(vehicle.offers(BookingType.pointToPoint), isTrue);
    expect(vehicle.offers(BookingType.hourly, hours: 4), isFalse);
  });

  test('booking window reads the API strings (sample response)', () {
    final window = BookingWindowModel.fromJson(const {
      'canScheduleAfterSeconds': '7200',
      'canScheduleBeforeSeconds': ' 5184000',
    });
    expect(window.earliest, const Duration(hours: 2));
    expect(window.latest, const Duration(days: 60));
  });

  test('booking window falls back to the app limits', () {
    final window = BookingWindowModel.fromJson(const {
      'canScheduleAfterSeconds': 7200,
      'canScheduleBeforeSeconds': 'soon',
    });
    expect(window.earliest, const Duration(hours: 2));
    expect(window.latest, const Duration(days: 60));
  });
}
