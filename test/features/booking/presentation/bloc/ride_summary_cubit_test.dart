import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_draft.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/ride_summary_cubit.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/payment_method_entity.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/card_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_test_harness.dart';
import '../../../../support/fake_booking_repository.dart';
import '../../../../support/fake_booking_updates_repository.dart';
import '../../../../support/fake_map_services.dart';

void main() {
  final draft = BookingDraft(
    type: BookingType.hourly,
    pickup: const PlaceAddress(
      name: 'Home',
      address: '',
      point: FakeLocationService.here,
    ),
    bookedHours: 3,
    boosterSeat: true,
    scheduledAt: DateTime(2026, 12, 24, 10),
    airportPickup: true,
    meetAndGreet: true,
  );
  BookingDraft transfer(PlaceAddress dropOff) => BookingDraft(
    type: BookingType.pointToPoint,
    pickup: draft.pickup,
    dropOff: dropOff,
    scheduledAt: draft.scheduledAt,
  );
  const other = PaymentMethodEntity(id: 'card-1', maskedCard: 'xxxx-1111');
  const defaultCard = PaymentMethodEntity(
    id: 'card-2',
    maskedCard: 'xxxx-4242',
    isDefault: true,
  );

  RideSummaryCubit cubit(
    FakeBookingRepository bookings, {
    List<PaymentMethodEntity> cards = const [other, defaultCard],
    FakeBookingUpdatesRepository? updates,
  }) => RideSummaryCubit(
    bookingUseCase: BookingUseCase(bookings),
    bookingUpdates: fakeBookingUpdates(updates),
    cardUseCase: CardUseCase(FakeCardRepository(cards)),
    authUseCase: AuthUseCase(RecordingAuthRepository()),
  );

  Future<void> book(RideSummaryCubit c) =>
      c.book(draft, vehicleId: 'v1', customerName: 'Ann', note: 'Gate 2');

  test('starts on the default card and the rider name', () async {
    final c = cubit(FakeBookingRepository());
    await c.loadCards();
    expect(c.state.selectedCardId, 'card-2');
    expect(c.customerName, 'Test User');
    await c.close();
  });

  test('Continue books the Where to? draft on the selected card with the name and note', () async {
    final bookings = FakeBookingRepository();
    final c = cubit(bookings);
    await c.loadCards();
    c.selectCard('card-1');
    await book(c);
    expect(c.state.bookingStatus, ApiStatus.success);
    expect(c.state.booking?.id, 'fake-booking');
    final params = bookings.created.single;
    expect(params.cardId, 'card-1');
    expect(params.vehicleId, 'v1');
    expect(params.draft.boosterSeat, draft.boosterSeat);
    expect(params.draft.note, 'Gate 2');
    expect(params.draft.meetAndGreetName, 'Ann');
    await c.close();
  });

  test('a booked ride is published for the Upcoming trips list', () async {
    final updates = FakeBookingUpdatesRepository();
    final published = <String?>[];
    final sub = updates.updates.listen((b) => published.add(b.id));
    final c = cubit(FakeBookingRepository(), updates: updates);
    await c.loadCards();
    await book(c);
    expect(published, ['fake-booking']);
    await sub.cancel();
    await c.close();
  });

  test('a failed card hold publishes nothing', () async {
    final updates = FakeBookingUpdatesRepository();
    final published = <String?>[];
    final sub = updates.updates.listen((b) => published.add(b.id));
    final c = cubit(
      FakeBookingRepository(createdStatus: BookingStatus.cancelled),
      updates: updates,
    );
    await c.loadCards();
    await book(c);
    expect(published, isEmpty);
    await sub.cancel();
    await c.close();
  });

  test('a booked ride saves its drop-off for suggestions', () async {
    const dropOff = PlaceAddress(
      placeId: 'jfk',
      name: 'JFK Airport',
      address: 'Queens',
      point: FakeLocationService.here,
    );
    final bookings = FakeBookingRepository();
    final c = cubit(bookings);
    await c.loadCards();
    await c.book(
      transfer(dropOff),
      vehicleId: 'v1',
      customerName: 'Ann',
      note: '',
    );
    expect(bookings.recentDropOffs, [dropOff]);
    await c.close();
  });

  test('a failed card hold saves no drop-off', () async {
    final bookings = FakeBookingRepository(
      createdStatus: BookingStatus.cancelled,
    );
    final c = cubit(bookings);
    await c.loadCards();
    await c.book(
      transfer(
        const PlaceAddress(
          name: 'JFK',
          address: '',
          point: FakeLocationService.here,
        ),
      ),
      vehicleId: 'v1',
      customerName: 'Ann',
      note: '',
    );
    expect(bookings.recentDropOffs, isEmpty);
    await c.close();
  });

  test('no card: asks to add one and books nothing', () async {
    final bookings = FakeBookingRepository();
    final c = cubit(bookings, cards: const []);
    await c.loadCards();
    await book(c);
    expect(c.state.bookingStatus, ApiStatus.error);
    expect(c.state.errorMessage, isNotEmpty);
    expect(bookings.created, isEmpty);
    await c.close();
  });

  test('a booking returned as cancelled is a failed card hold', () async {
    final c = cubit(
      FakeBookingRepository(createdStatus: BookingStatus.cancelled),
    );
    await c.loadCards();
    await book(c);
    expect(c.state.bookingStatus, ApiStatus.error);
    expect(c.state.booking, isNull);
    expect(c.state.errorMessage, isNotEmpty);
    await c.close();
  });

  test('an added card is shown first and selected', () async {
    final c = cubit(FakeBookingRepository());
    await c.loadCards();
    const added = PaymentMethodEntity(id: 'card-3', maskedCard: 'xxxx-0005');
    await c.cardAdded(added);
    expect(c.state.cards.first.id, added.id);
    expect(c.state.cards.where((c) => c.isDefault).single.id, added.id);
    expect(c.state.selectedCardId, 'card-3');
    await c.close();
  });
}
