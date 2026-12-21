import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/features/profile/data/data_sources/local/card_local_data_source.dart';
import 'package:customer_lux_enroute/features/profile/data/data_sources/remote/card_remote_data_source.dart';
import 'package:customer_lux_enroute/features/profile/data/repositories/card_repository_impl.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/add_card_param.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/payment_method_entity.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_auth_service.dart';
import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';
import '../../../support/fake_secure_storage.dart';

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
    BaseStorageService? storage,
    BaseAuthService? auth,
  }) => CardRepositoryImpl(
    remote: CardRemoteDataSourceImpl(
      DioApiService(dio: Dio()..httpClientAdapter = adapter),
    ),
    local: CardLocalDataSourceImpl(storage ?? FakeSecureStorage()),
    authService: auth ?? FakeAuthService(userId: 'u1'),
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

  group('stored cards', () {
    Map<String, dynamic> cardJson(String id, {bool isDefault = false}) => {
      'cardId': id,
      'maskedCard': '**** **** **** 4242',
      'cardScheme': 'visa',
      'cardType': 'debit',
      'nameOnCard': 'John Doe',
      'expiryMonth': 12,
      'expiryYear': 2029,
      'isDefault': isDefault,
      'userId': 'u1',
      'stripeCustomerId': 'cus_1',
      'paymentMethodId': 'pm_$id',
      'status': 'active',
      'creationDate': '2026-12-01T10:00:00.000Z',
      'insertDate': 1796119200,
    };
    FakeHttpAdapter list() => FakeHttpAdapter.fixed(200, {
      'data': {
        'cardList': [cardJson('c1', isDefault: true), cardJson('c2')],
      },
    });
    FakeHttpAdapter ok() => FakeHttpAdapter.fixed(200, {'message': 'Success'});

    late FakeSecureStorage storage;
    late FakeAuthService auth;
    setUp(() {
      storage = FakeSecureStorage();
      auth = FakeAuthService(userId: 'u1');
    });

    CardRepositoryImpl repo(FakeHttpAdapter adapter) =>
        repository(adapter, storage: storage, auth: auth);
    Future<List<PaymentMethodEntity>> read(
      FakeHttpAdapter adapter, {
      bool refresh = false,
    }) async =>
        (await repo(adapter).getCards(refresh: refresh))
            .getOrElse(() => throw StateError('failed'));

    test('loaded once, then read back with every field', () async {
      final first = list();
      final loaded = await read(first);
      expect(first.requests.length, 1);
      final later = list();
      expect(await read(later), loaded);
      expect(later.requests, isEmpty);
      await read(later, refresh: true);
      expect(later.requests.length, 1);
    });

    test('an empty list is stored too', () async {
      await read(
        FakeHttpAdapter.fixed(200, {
          'data': {'cardList': <Object>[]},
        }),
      );
      final later = list();
      expect(await read(later), isEmpty);
      expect(later.requests, isEmpty);
    });

    test('add, set default and delete update the stored list', () async {
      await read(list());
      await repo(FakeHttpAdapter.fixed(200, {'data': cardJson('c3')}))
          .addCard(params);
      final offline = ok();
      var cards = await read(offline);
      expect(cards.map((c) => (c.id, c.isDefault)), [
        ('c3', true),
        ('c1', false),
        ('c2', false),
      ]);
      await repo(ok()).setDefaultCard('c2', isDefault: true);
      await repo(ok()).deleteCard('c3');
      cards = await read(offline);
      expect(cards.map((c) => (c.id, c.isDefault)), [
        ('c2', true),
        ('c1', false),
      ]);
      expect(offline.requests, isEmpty);
    });

    test('an added card missing from the response forces a reload', () async {
      await read(list());
      await repo(ok()).addCard(params);
      final later = list();
      await read(later);
      expect(later.requests.length, 1);
    });

    test('a failed delete keeps the stored list', () async {
      await read(list());
      await repo(FakeHttpAdapter.fixed(400, {'message': 'Failure'}))
          .deleteCard('c1');
      expect((await read(ok())).length, 2);
    });

    test('never the full number or CVC', () async {
      await read(list());
      await repo(FakeHttpAdapter.fixed(200, {'data': cardJson('c3')}))
          .addCard(params);
      final raw = storage.values[KeyConstants.paymentCards]!;
      expect(raw, isNot(contains(params.number)));
      expect(raw.toLowerCase(), isNot(contains('cvc')));
    });

    test('another account never gets them; bad data reloads', () async {
      await read(list());
      auth.userId = 'u2';
      final other = list();
      await read(other);
      expect(other.requests.length, 1);

      storage.values[KeyConstants.paymentCards] = 'not json';
      final reload = list();
      expect((await read(reload)).length, 2);
      expect(reload.requests.length, 1);
    });

    test('warmUp reads storage into memory; logout forgets it', () async {
      await read(list());
      final adapter = list();
      final fresh = repo(adapter);
      auth.authState.value = true;
      expect(fresh.storedCards, isNull);
      await fresh.warmUp();
      expect(fresh.storedCards?.length, 2);
      expect(adapter.requests, isEmpty);
      auth.authState.value = false;
      expect(fresh.storedCards, isNull);
    });

    test('a response after logout is not stored', () async {
      final pending = repo(list()).getCards();
      await Future<void>.delayed(Duration.zero);
      auth.userId = null;
      await pending;
      expect(storage.values, isEmpty);
    });
  });

  test('CardScheme.fromName reads API values and Stripe brands', () {
    expect(CardScheme.fromName('MasterCard'), CardScheme.mastercard);
    expect(CardScheme.fromName('AmericanExpress'), CardScheme.amex);
    expect(CardScheme.fromName('Discover'), CardScheme.discover);
    expect(CardScheme.fromName('JCB'), CardScheme.jcb);
    expect(CardScheme.fromName('DinersClub'), CardScheme.dinersClub);
    expect(CardScheme.fromName('diners'), CardScheme.dinersClub);
    expect(CardScheme.fromName('UnionPay'), CardScheme.unionPay);
    expect(CardScheme.fromName('cartes_bancaires'), CardScheme.cartesBancaires);
    expect(CardScheme.fromName('eftpos_au'), CardScheme.eftposAu);
    expect(CardScheme.fromName('Interac'), CardScheme.interac);
    for (final scheme in CardScheme.values) {
      expect(CardScheme.fromName(scheme.apiValue), scheme);
    }
    expect(CardScheme.fromName('Maestro'), CardScheme.other);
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
