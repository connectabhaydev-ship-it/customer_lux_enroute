import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/rating/data/data_sources/remote/rating_remote_data_source.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/rate_driver_params.dart';
import 'package:customer_lux_enroute/features/rating/domain/entities/retry_tip_params.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';

/// `data` of both rating endpoints (API doc, "9. Ratings").
Map<String, dynamic> _data({
  String message = 'Tip paid successfully',
  String tipStatus = 'completed',
  String reason = '',
}) => {
  'message': message,
  'bookingId': 'b1',
  'userRatingId': 'r1',
  'isRatingSkippedByUser': false,
  'payableAmount': 85.5,
  'totalPayableAmount': tipStatus == 'completed' ? 100.5 : 85.5,
  'tipForDriver': 15,
  'isTipIncluded': true,
  'transactionStatusForTip': tipStatus,
  'tipFailureReason': reason,
  'canRetryTip': tipStatus == 'failure',
  'driverDetails': {'driverId': 'd1', 'fullName': 'Test Driver'},
  'ratingByUser': {'_id': 'r1', 'rating': 5},
};

void main() {
  setUpAll(
    () => EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    ),
  );

  RatingRemoteDataSourceImpl source(FakeHttpAdapter adapter) =>
      RatingRemoteDataSourceImpl(
        DioApiService(dio: Dio()..httpClientAdapter = adapter),
      );

  FakeHttpAdapter answering(Object? data, {int status = 200}) =>
      FakeHttpAdapter.fixed(status, {
        'message': status == 200 ? 'Success' : 'Failure',
        'data': data,
      });

  const rating = RateDriverParams(bookingId: 'b1', rating: 5);
  const retry = RetryTipParams(bookingId: 'b1');

  test('rateDriver parses every field and data.message', () async {
    final result = await source(
      answering(_data(message: 'Rating submitted successfully')),
    ).rateDriver(rating);
    expect(result.message, 'Rating submitted successfully');
    final r = result.rating!;
    expect(r.bookingId, 'b1');
    expect(r.userRatingId, 'r1');
    expect(r.isRatingSkippedByUser, isFalse);
    expect((r.payableAmount, r.totalPayableAmount), (85.5, 100.5));
    expect((r.tipForDriver, r.isTipIncluded), (15, true));
    expect(r.tipStatus, TipStatus.completed);
    expect((r.tipFailureReason, r.canRetryTip), (null, false));
    expect(r.driver?.id, 'd1');
    expect(r.driver?.fullName, 'Test Driver');
    expect(r.ratingByUser?.rating, 5);
  });

  test('a response without an object has no rating', () async {
    final text = await source(answering('Rated')).rateDriver(rating);
    expect((text.rating, text.message), (null, 'Rated'));
    final plain = await source(answering(null)).rateDriver(rating);
    expect((plain.rating, plain.message), (null, ''));
  });

  test('retryTip posts only the fields that are set', () async {
    final adapter = answering(_data());
    final api = source(adapter);
    await api.retryTip(retry);
    await api.retryTip(
      const RetryTipParams(bookingId: 'b1', tip: 10, cardId: 'c2'),
    );
    expect(adapter.requests.first.path, endsWith(ApiEndpoints.retryTip));
    expect(adapter.requests.first.method, 'POST');
    expect(adapter.requests.map((r) => r.data), [
      {'bookingId': 'b1'},
      {'bookingId': 'b1', 'tipForDriver': 10, 'cardId': 'c2'},
    ]);
  });

  test('retryTip: a 400 with an object is a declined charge', () async {
    final result = await source(
      answering(
        _data(message: 'Declined', tipStatus: 'failure', reason: 'No funds'),
        status: 400,
      ),
    ).retryTip(retry);
    expect(result.rating!.tipStatus, TipStatus.failure);
    expect(result.rating!.tipFailureReason, 'No funds');
    expect(result.rating!.canRetryTip, isTrue);
    expect(result.message, 'Declined');
  });

  test('retryTip: a 400 with text and a 409 are thrown', () async {
    await expectLater(
      source(answering('Invalid card', status: 400)).retryTip(retry),
      throwsA(
        isA<BadRequestException>().having(
          (e) => e.message,
          'message',
          'Invalid card',
        ),
      ),
    );
    await expectLater(
      source(answering('In progress', status: 409)).retryTip(retry),
      throwsA(isA<ConflictException>()),
    );
  });
}
