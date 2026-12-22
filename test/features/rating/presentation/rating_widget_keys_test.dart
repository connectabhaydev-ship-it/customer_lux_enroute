import 'dart:async';

import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_driver.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_entity.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_rating.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_updates_use_case.dart';
import 'package:customer_lux_enroute/features/rating/data/models/rating_question_model.dart';
import 'package:customer_lux_enroute/features/rating/data/models/request/rate_driver_request_model.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/rate_driver_params.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/rating_question.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/retry_tip_params.dart';
import 'package:customer_lux_enroute/features/rating/domain/repositories/rating_repository.dart';
import 'package:customer_lux_enroute/features/rating/domain/use_cases/rating_use_case.dart';
import 'package:customer_lux_enroute/features/rating/presentation/bloc/rate_driver_cubit.dart';
import 'package:customer_lux_enroute/features/rating/presentation/bloc/rating_questions_cubit.dart';
import 'package:customer_lux_enroute/features/rating/presentation/screens/rate_driver_screen.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart' show setUpAuthScreens;
import '../../../support/fake_booking_updates_repository.dart';

class _FakeRatingRepository implements RatingRepository {
  final List<RateDriverParams> sent = [];

  /// What the server returns after rating; null = no object in `data`.
  BookingRating? rating;

  /// Thrown instead, when set.
  Exception? error;

  @override
  Future<Either<Exception, List<RatingQuestion>>> getQuestions() async =>
      const Right([RatingQuestion(id: 'q1', text: 'Clean car')]);

  @override
  Future<Either<Exception, ({BookingRating? rating, String message})>>
  rateDriver(RateDriverParams params) async {
    sent.add(params);
    if (error case final e?) return Left(e);
    return Right((rating: rating, message: ''));
  }

  @override
  Future<Either<Exception, ({BookingRating? rating, String message})>> retryTip(
    RetryTipParams params,
  ) => throw UnimplementedError();
}

void main() {
  late _FakeRatingRepository repo;
  late FakeBookingUpdatesRepository updates;

  setUp(() async {
    await setUpAuthScreens();
    repo = _FakeRatingRepository();
    updates = FakeBookingUpdatesRepository();
    final useCase = RatingUseCase(repo);
    getIt
      ..registerFactory(() => RatingQuestionsCubit(ratingUseCase: useCase))
      ..registerFactoryParam<RateDriverCubit, String, void>(
        (id, _) => RateDriverCubit(
          bookingId: id,
          ratingUseCase: useCase,
          bookingUpdates: BookingUpdatesUseCase(updates),
        ),
      );
  });
  tearDown(getIt.reset);

  final trip = TripEntity(
    id: 'b1',
    vehicleType: 'Sedan',
    durationMinutes: 12,
    distanceMiles: 4.6,
    fare: 80,
    currencyCode: 'USD',
    pickupAddress: 'Pickup address',
    dropOffAddress: 'Drop-off address',
    scheduledAt: DateTime(2026, 10, 13, 9),
    status: TripStatus.completed,
    createdAt: DateTime(2026, 10, 13, 9),
    driver: const BookingDriver(
      id: 'd1',
      fullName: 'Cameron W',
      avgRating: 4.5,
    ),
  );

  /// Rate Driver pushed over a stand-in screen (Trip Details / Active Ride).
  Future<void> open(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
        GoRoute(
          path: RateDriverScreen.routeName,
          builder: (_, state) =>
              RateDriverScreen(trip: state.extra! as TripEntity),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    unawaited(router.push<void>(RateDriverScreen.routeName, extra: trip));
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  testWidgets('RatingWidgetKeys are wired', (tester) async {
    await open(tester);
    for (final key in [
      RatingWidgetKeys.page,
      RatingWidgetKeys.appBar,
      RatingWidgetKeys.skipLink,
      RatingWidgetKeys.titleText,
      RatingWidgetKeys.bookedOnText,
      RatingWidgetKeys.ratingBar,
      RatingWidgetKeys.driverHeader,
      RatingWidgetKeys.questionChip('q1'),
      if (AppConstants.tipsEnabled)
        for (final option in TipOption.values)
          RatingWidgetKeys.tipChip(option.name),
      RatingWidgetKeys.remarksField,
      RatingWidgetKeys.submitButton,
      for (var star = 1; star <= 5; star++) CommonWidgetKeys.ratingStar(star),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.byKey(RatingWidgetKeys.tipAmountField), findsNothing);

    // TODO(tips): tipping is hidden while AppConstants.tipsEnabled is false.
    if (!AppConstants.tipsEnabled) {
      expect(find.byKey(RatingWidgetKeys.tipChip('other')), findsNothing);
      return;
    }
    await tapVisible(tester, RatingWidgetKeys.tipChip('other'));
    expect(find.byKey(RatingWidgetKeys.tipAmountField), findsOneWidget);
  });

  testWidgets('Submit sends stars, question, remarks and a typed tip', (
    tester,
  ) async {
    await open(tester);
    await tapVisible(tester, CommonWidgetKeys.ratingStar(4));
    await tapVisible(tester, RatingWidgetKeys.questionChip('q1'));
    await tapVisible(tester, RatingWidgetKeys.tipChip('other'));
    await tester.enterText(find.byKey(RatingWidgetKeys.tipAmountField), '7.5');
    await tester.enterText(find.byKey(RatingWidgetKeys.remarksField), 'Nice');
    await tapVisible(tester, RatingWidgetKeys.submitButton);
    expect(
      repo.sent.single,
      const RateDriverParams(
        bookingId: 'b1',
        rating: 4,
        remarks: 'Nice',
        questionIds: ['q1'],
        tip: 7.5,
      ),
    );
    // No object in the response: it is re-read; the screen closes.
    expect(updates.refreshed, ['b1']);
    expect(find.byKey(RatingWidgetKeys.page), findsNothing);
  }, skip: !AppConstants.tipsEnabled); // TODO(tips): tipping hidden.

  testWidgets('Skip publishes the returned result without a fetch', (
    tester,
  ) async {
    const rated = BookingRating(bookingId: 'b1', isRatingSkippedByUser: true);
    repo.rating = rated;
    final published = <BookingRating>[];
    final sub = updates.ratings.listen(published.add);
    addTearDown(sub.cancel);
    await open(tester);
    await tapVisible(tester, RatingWidgetKeys.skipLink);
    expect(repo.sent.single, const RateDriverParams.skip('b1'));
    expect(published, [rated]);
    expect(updates.refreshed, isEmpty);
    expect(find.byKey(RatingWidgetKeys.page), findsNothing);
  });

  testWidgets('409: waits, then closes if the first send rated it', (
    tester,
  ) async {
    repo.error = const ConflictException('In progress');
    updates.bookings['b1'] = const BookingEntity(id: 'b1', userRatingId: 'r1');
    await open(tester);
    await tester.tap(find.byKey(RatingWidgetKeys.submitButton));
    await tester.pump();
    expect(updates.refreshed, isEmpty);
    await tester.pump(AppConstants.tipChargeWait);
    await tester.pumpAndSettle();
    expect(updates.refreshed, ['b1']);
    expect(find.byKey(RatingWidgetKeys.page), findsNothing);
  });

  testWidgets('Other without an amount is not sent', (tester) async {
    await open(tester);
    await tapVisible(tester, RatingWidgetKeys.tipChip('other'));
    await tapVisible(tester, RatingWidgetKeys.submitButton);
    expect(repo.sent, isEmpty);
    expect(find.text('Enter a tip amount above 0'), findsOneWidget);
  }, skip: !AppConstants.tipsEnabled); // TODO(tips): tipping hidden.

  test('request body: rating with tip, and skip', () {
    expect(
      const RateDriverRequestModel(
        RateDriverParams(bookingId: 'b1', rating: 5, remarks: ' ', tip: 10),
      ).toJson(),
      {'bookingId': 'b1', 'rating': 5, 'tipForDriver': 10},
    );
    expect(const RateDriverRequestModel(RateDriverParams.skip('b1')).toJson(), {
      'bookingId': 'b1',
      'isRatingSkippedByUser': true,
    });
  });

  test('questions parse every field, in sortOrder, and round-trip', () {
    final questions = RatingQuestionModel.listFromJson([
      {
        'type': 'user',
        'question': 'Arrived on time',
        'sortOrder': 4,
        'insertDate': 1796884918,
        'questionId': 'q4',
      },
      {
        'type': 'user',
        'question': 'Professional and courteous',
        'sortOrder': 1,
        'insertDate': 1796884918,
        'questionId': 'q1',
      },
      {'questionId': 'q9'},
    ]);
    expect([for (final q in questions) q.id], ['q1', 'q4']);
    final first = questions.first;
    expect(first.text, 'Professional and courteous');
    expect(first.type, 'user');
    expect(first.sortOrder, 1);
    expect(
      first.insertedAt,
      DateTime.fromMillisecondsSinceEpoch(1796884918 * 1000),
    );
    expect(RatingQuestionModel.listFromJson([first.toJson()]), [first]);
  });
}
