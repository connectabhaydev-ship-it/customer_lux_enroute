import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/features/profile/data/data_sources/remote/card_remote_data_source.dart';
import 'package:customer_lux_enroute/features/profile/data/repositories/card_repository_impl.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/add_card_param.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';

void main() {
  setUpAll(
    () => EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    ),
  );

  const params = AddCardParams(
    number: '4242424242424242',
    cvc: '123',
    expiryMonth: 12,
    expiryYear: 2029,
    holderName: 'John Doe',
  );

  CardRepositoryImpl repository(
    FakeHttpAdapter adapter, {
    BaseCardTokenService? tokens,
  }) => CardRepositoryImpl(
    remote: CardRemoteDataSourceImpl(
      DioApiService(dio: Dio()..httpClientAdapter = adapter),
    ),
    cardTokenService: tokens ?? _FakeTokens(),
  );

  test('getCards parses data.cardList', () async {
    final adapter = FakeHttpAdapter.fixed(200, {
      'message': 'Success',
      'data': {
        'cardList': [
          {
            'cardId': 'c1',
            'maskedCard': '**** **** **** 4242',
            'cardScheme': 'visa',
            'nameOnCard': 'John Doe',
            'expiryMonth': 12,
            'expiryYear': 2029,
            'isDefault': true,
          },
          {'cardId': 'c2', 'maskedCard': '**** 0005', 'cardScheme': 'amex'},
        ],
      },
    });
    final cards = (await repository(
      adapter,
    ).getCards()).getOrElse(() => throw StateError('failed'));
    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, ApiEndpoints.cards);
    expect(cards.first.id, 'c1');
    expect(cards.first.last4, '4242');
    expect(cards.first.scheme, CardScheme.visa);
    expect(cards.first.isDefault, isTrue);
    expect(cards.last.scheme, CardScheme.amex);
    expect(cards.last.last4, '0005');
  });

  test('addCard tokenizes, then posts the token without number/CVC', () async {
    final tokens = _FakeTokens();
    final adapter = FakeHttpAdapter.fixed(200, {
      'statusCode': 200,
      'message': 'Success',
      'data': {
        'cardId': 'c9',
        'nameOnCard': 'John Doe',
        'cardScheme': 'visa',
        'cardType': 'credit',
        'expiryMonth': 12,
        'expiryYear': 2029,
        'maskedCard': '**** **** **** 4242',
        'isDefault': false,
      },
    });
    final result = (await repository(adapter, tokens: tokens).addCard(params))
        .getOrElse(() => throw StateError('failed'));
    expect(result.message, '');
    expect(result.card?.id, 'c9');
    expect(result.card?.last4, '4242');
    expect(result.card?.scheme, CardScheme.visa);
    expect(result.card?.funding, CardFunding.credit);
    expect(result.card?.holderName, 'John Doe');
    expect(tokens.requests.single.number, params.number);
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, ApiEndpoints.cards);
    expect(request.data, {
      'cardToken': 'tok_test',
      'nameOnCard': 'John Doe',
      'maskedCard': '**** **** **** 4242',
      'cardScheme': 'visa',
      'cardType': 'credit',
      'expiryMonth': 12,
      'expiryYear': 2029,
      'isDefault': true,
    });
  });

  test('addCard: a token failure never calls the API', () async {
    final adapter = FakeHttpAdapter.fixed(200, {'message': 'Success'});
    final result = await repository(
      adapter,
      tokens: _FakeTokens(failure: const BadRequestException('Declined')),
    ).addCard(params);
    expect(result.fold((e) => e.toString(), (_) => ''), 'Declined');
    expect(adapter.requests, isEmpty);
  });

  test('setDefaultCard posts the cardId and isDefault', () async {
    final adapter = FakeHttpAdapter.fixed(200, {'message': 'Success'});
    await repository(adapter).setDefaultCard('c1', isDefault: false);
    expect(adapter.requests.single.path, ApiEndpoints.setDefaultCard);
    expect(adapter.requests.single.data, {'cardId': 'c1', 'isDefault': false});
  });

  test('deleteCard: DELETE /api/card/{id}; server reason on failure', () async {
    final ok = FakeHttpAdapter.fixed(200, {'message': 'Success'});
    expect(
      await repository(ok).deleteCard('c1'),
      const Right<Exception, String>(''),
    );
    expect(ok.requests.single.method, 'DELETE');
    expect(ok.requests.single.path, ApiEndpoints.cardById('c1'));

    final failed = FakeHttpAdapter.fixed(400, {
      'message': 'Failure',
      'data': 'Default card cannot be deleted',
    });
    final result = await repository(failed).deleteCard('c1');
    expect(
      result.fold((e) => e.toString(), (_) => ''),
      contains('Default card cannot be deleted'),
    );
  });

  test('CardScheme.fromName reads API values and Stripe brands', () {
    expect(CardScheme.fromName('MasterCard'), CardScheme.mastercard);
    expect(CardScheme.fromName('AmericanExpress'), CardScheme.amex);
    expect(CardScheme.fromName('Discover'), CardScheme.discover);
    expect(CardScheme.fromName('JCB'), CardScheme.other);
    expect(CardScheme.fromName(null), CardScheme.other);
  });
}

class _FakeTokens implements BaseCardTokenService {
  _FakeTokens({this.failure});

  final Exception? failure;
  final List<CardTokenRequest> requests = [];

  @override
  Future<CardToken> createCardToken(CardTokenRequest card) async {
    requests.add(card);
    final error = failure;
    if (error != null) throw error;
    return const CardToken(
      id: 'tok_test',
      scheme: CardScheme.visa,
      funding: CardFunding.credit,
      last4: '4242',
      expiryMonth: 12,
      expiryYear: 2029,
    );
  }
}
