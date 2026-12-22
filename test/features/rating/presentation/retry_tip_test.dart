import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:customer_lux_enroute/features/booking/data/models/booking_driver_model.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_entity.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_fare.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_payment.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_rating.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/payment_method_entity.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/card_use_case.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/payment_methods/payment_methods_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/widgets/payment_card_picker.dart';
import 'package:customer_lux_enroute/features/rating/data/models/ride_rating_model.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/rate_driver_params.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/rating_question.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/retry_tip_params.dart';
import 'package:customer_lux_enroute/features/rating/domain/repositories/rating_repository.dart';
import 'package:customer_lux_enroute/features/rating/domain/use_cases/rating_use_case.dart';
import 'package:customer_lux_enroute/features/rating/presentation/bloc/retry_tip_cubit.dart';
import 'package:customer_lux_enroute/features/rating/presentation/widgets/retry_tip_sheet.dart';
import 'package:customer_lux_enroute/features/trip_history/data/models/trip_model.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_details_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/trip_details_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/widgets/trip_scope.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_booking_updates_repository.dart';
import '../../../support/fake_ride_tracking_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

class _FakeRatingRepository implements RatingRepository {
  final List<RetryTipParams> retried = [];
  Either<Exception, ({BookingRating? rating, String message})> result =
      const Right((rating: null, message: ''));

  @override
  Future<Either<Exception, ({BookingRating? rating, String message})>> retryTip(
    RetryTipParams params,
  ) async {
    retried.add(params);
    return result;
  }

  @override
  Future<Either<Exception, List<RatingQuestion>>> getQuestions() =>
      throw UnimplementedError();

  @override
  Future<Either<Exception, ({BookingRating? rating, String message})>>
  rateDriver(RateDriverParams params) => throw UnimplementedError();
}

BookingEntity _booking(TipStatus tip, {bool canRetry = false, String? why}) =>
    BookingEntity(
      id: 'b1',
      status: BookingStatus.completed,
      scheduledAt: DateTime(2026, 10, 13, 9),
      driver: const BookingDriverModel(id: 'd1', fullName: 'Test Driver'),
      fare: const BookingFare(
        payableAmount: 180,
        totalPayableAmount: 180,
        tipForDriver: 15,
      ),
      payment: BookingPayment(
        cardId: 'c2',
        transactionStatusForTip: tip,
        canRetryTip: canRetry,
        tipFailureReason: why,
      ),
    );

/// `data` of `POST /api/rating/user/tip`.
BookingRating _result(TipStatus tip, {String? why}) => BookingRating(
  bookingId: 'b1',
  userRatingId: 'r1',
  payableAmount: 180,
  totalPayableAmount: tip == TipStatus.completed ? 195 : 180,
  tipForDriver: 15,
  isTipIncluded: true,
  tipStatus: tip,
  tipFailureReason: why,
  canRetryTip: tip == TipStatus.failure,
  ratingByUser: const RideRatingModel(id: 'r1', rating: 5),
);

void main() {
  late _FakeRatingRepository repo;
  late FakeBookingUpdatesRepository updates;

  final failed = _booking(
    TipStatus.failure,
    canRetry: true,
    why: 'Card declined',
  );
  final paid = _booking(TipStatus.completed);

  RetryTipCubit cubit() => RetryTipCubit(
    bookingId: 'b1',
    ratingUseCase: RatingUseCase(repo),
    bookingUpdates: fakeBookingUpdates(updates),
  );

  void registerCards(List<PaymentMethodEntity> cards) {
    if (getIt.isRegistered<PaymentMethodsCubit>()) {
      getIt.unregister<PaymentMethodsCubit>();
    }
    getIt.registerFactory(
      () => PaymentMethodsCubit(
        cardUseCase: CardUseCase(FakeCardRepository(cards)),
      ),
    );
  }

  setUp(() {
    repo = _FakeRatingRepository();
    updates = FakeBookingUpdatesRepository();
  });

  group('RetryTipCubit', () {
    late List<BookingRating> published;

    setUp(() {
      published = [];
      final sub = updates.ratings.listen(published.add);
      addTearDown(sub.cancel);
    });

    test('paid (or already paid): published, no fetch', () async {
      final result = _result(TipStatus.completed);
      repo.result = Right((rating: result, message: 'Tip paid successfully'));
      final c = cubit();
      await c.retry();
      expect(repo.retried, [const RetryTipParams(bookingId: 'b1')]);
      expect(published, [result]);
      expect(updates.refreshed, isEmpty);
      expect(c.state.apiStatus, ApiStatus.success);
      expect(c.state.successMessage, 'Tip paid successfully');
    });

    test('declined: published, its reason is the error', () async {
      final result = _result(TipStatus.failure, why: 'No funds');
      repo.result = Right((rating: result, message: 'Charge failed'));
      final c = cubit();
      await c.retry();
      expect(published, [result]);
      expect(updates.refreshed, isEmpty);
      expect(c.state.apiStatus, ApiStatus.error);
      expect(c.state.errorMessage, 'No funds');
    });

    test('a failed request reports its error', () async {
      repo.result = Left(Exception('offline'));
      final c = cubit();
      await c.retry();
      expect(c.state.apiStatus, ApiStatus.error);
      expect(c.state.errorMessage, contains('offline'));
      expect(updates.refreshed, isEmpty);
    });

    for (final (name, booking, status) in [
      ('went through', paid, ApiStatus.success),
      ('is not done', failed, ApiStatus.error),
    ]) {
      testWidgets('409: waits, re-reads; the running charge $name', (
        tester,
      ) async {
        repo.result = const Left(ConflictException('In progress'));
        updates.bookings['b1'] = booking;
        final c = cubit();
        final done = c.retry();
        await tester.pump();
        expect(c.state.apiStatus, ApiStatus.loading);
        expect(updates.refreshed, isEmpty);
        await tester.pump(AppConstants.tipChargeWait);
        await done;
        expect(updates.refreshed, ['b1']);
        expect(c.state.apiStatus, status);
        expect(
          c.state.errorMessage,
          status == ApiStatus.error ? 'In progress' : isNull,
        );
      });
    }
  });

  test('applyRating changes the rating and tip, keeps the rest', () {
    final trip = TripModel.fromBooking(failed)!;
    final next = TripModel.applyRating(trip, _result(TipStatus.completed));
    expect((next.amountPaid, next.fareAmount), (195, 180));
    expect(next.isTipPaid, isTrue);
    expect((next.canRetryTip, next.tipFailureReason), (false, null));
    expect((next.userRatingId, next.userRating?.rating), ('r1', 5));
    expect(next.driver, trip.driver);
    expect((next.status, next.scheduledAt), (trip.status, trip.scheduledAt));
  });

  testWidgets('a failed tip shows why; Retry Tip marks it paid', (
    tester,
  ) async {
    await setUpAuthScreens();
    await getIt.unregister<TripDetailsCubit>();
    registerCards(const [
      PaymentMethodEntity(id: 'c1', maskedCard: '**** 4242', isDefault: true),
      PaymentMethodEntity(id: 'c2', maskedCard: '**** 0005'),
    ]);
    final alerts = getIt<BaseAlertService>() as SilentAlertService;
    addTearDown(getIt.reset);
    HydratedBloc.storage = InMemoryHydratedStorage();
    getIt
      ..registerFactoryParam<RetryTipCubit, String, void>((_, _) => cubit())
      ..registerFactoryParam<TripDetailsCubit, String, void>(
        (id, _) => TripDetailsCubit(
          tripId: id,
          bookingUpdates: fakeBookingUpdates(updates),
          rideTracking: fakeRideTracking(),
        ),
      );
    repo.result = Right((rating: _result(TipStatus.completed), message: ''));

    await tester.pumpWidget(
      authApp(
        TripScope(
          tripId: 'b1',
          trip: TripModel.fromBooking(failed),
          builder: (_, trip) => TripDetailsScreen(trip: trip),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final banner = find.byKey(
      TripHistoryWidgetKeys.detailsTipFailedBanner,
      skipOffstage: false,
    );
    final button = find.byKey(
      TripHistoryWidgetKeys.detailsRetryTipButton,
      skipOffstage: false,
    );
    expect(banner, findsOneWidget);
    expect(find.text('Card declined', skipOffstage: false), findsOneWidget);

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();

    // The sheet starts on the failed amount and the ride's card.
    for (final key in [
      RatingWidgetKeys.retryTipSheet,
      RatingWidgetKeys.retryTipAmountField,
      RatingWidgetKeys.retryTipAddCardLink,
      RatingWidgetKeys.retryTipCardTile('c1'),
      RatingWidgetKeys.retryTipCardTile('c2'),
      RatingWidgetKeys.retryTipPayButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(repo.retried, isEmpty);
    PaymentCardPicker picker() => tester.widget(find.byType(PaymentCardPicker));
    expect(picker().selectedId, 'c2');
    expect(
      find.descendant(
        of: find.byKey(RatingWidgetKeys.retryTipAmountField),
        matching: find.text('15'),
      ),
      findsOneWidget,
    );

    // An amount of 0 is not sent.
    final amount = find.byKey(RatingWidgetKeys.retryTipAmountField);
    final pay = find.byKey(RatingWidgetKeys.retryTipPayButton);
    await tester.enterText(amount, '0');
    await tester.tap(pay);
    await tester.pumpAndSettle();
    expect(repo.retried, isEmpty);

    await tester.enterText(amount, '7.5');
    final otherCard = find.byKey(RatingWidgetKeys.retryTipCardTile('c1'));
    await tester.ensureVisible(otherCard);
    await tester.tap(otherCard);
    await tester.pumpAndSettle();
    expect(picker().selectedId, 'c1');
    await tester.tap(pay);
    await tester.pumpAndSettle();
    expect(repo.retried, [
      const RetryTipParams(bookingId: 'b1', tip: 7.5, cardId: 'c1'),
    ]);
    expect(updates.refreshed, isEmpty);
    expect(alerts.messages, ['Your tip was paid']);
    expect(banner, findsNothing);
    expect(button, findsNothing);
    expect(find.text('Paid', skipOffstage: false), findsOneWidget);
  }, skip: !AppConstants.tipsEnabled); // TODO(tips): tipping hidden.

  testWidgets('without saved cards the ride card is used', (tester) async {
    await setUpAuthScreens();
    addTearDown(getIt.reset);
    registerCards(const []);
    RetryTipChoice? choice;
    await tester.pumpWidget(
      authApp(
        Builder(
          builder: (context) => AppButton.primary(
            label: 'open',
            onPressed: () async =>
                choice = await RetryTipSheet.show(context, tip: 15),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(RatingWidgetKeys.retryTipRideCardText), findsOneWidget);
    await tester.tap(find.byKey(RatingWidgetKeys.retryTipPayButton));
    await tester.pumpAndSettle();
    expect(choice, (tip: 15, cardId: null));
  });
}
