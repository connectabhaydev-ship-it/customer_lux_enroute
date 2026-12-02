import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/add_card_param.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/payment_method_entity.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/card_use_case.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/add_card/add_card_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/payment_methods/payment_methods_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_test_harness.dart';

void main() {
  const card = PaymentMethodEntity(id: 'c1', maskedCard: '**** 4242');
  const other = PaymentMethodEntity(id: 'c2', maskedCard: '**** 0005');

  group('PaymentMethodsCubit', () {
    test('first load: loading with no cards, then the list', () async {
      final cubit = PaymentMethodsCubit(
        cardUseCase: CardUseCase(FakeCardRepository(const [card])),
      );
      expect(cubit.state.isFirstLoad, isTrue);
      await cubit.load();
      expect(cubit.state.cards, const [card]);
      expect(cubit.state.isFirstLoad, isFalse);
    });

    test('a failed refresh keeps the cards and reports the error', () async {
      final repo = FakeCardRepository(const [card]);
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
      await cubit.load();
      repo.failure = const FetchDataException('Offline');
      await cubit.load();
      expect(cubit.state.cards, const [card]);
      expect(cubit.state.errorMessage, 'Offline');
    });

    test('remove deletes on the server, then from the list', () async {
      final repo = FakeCardRepository(const [card, other]);
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
      await cubit.load();
      await cubit.remove('c1');
      expect(repo.deleted, ['c1']);
      expect(cubit.state.cards, const [other]);
      expect(cubit.state.successMessage, '');
      expect(cubit.state.deletingId, isNull);
    });

    test('a failed delete keeps the card', () async {
      final repo = FakeCardRepository(const [card]);
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
      await cubit.load();
      repo.failure = const BadRequestException('Default card');
      await cubit.remove('c1');
      expect(cubit.state.cards, const [card]);
      expect(cubit.state.errorMessage, 'Default card');
    });
  });

  group('AddCardCubit', () {
    const params = AddCardParams(
      number: '4242424242424242',
      cvc: '123',
      expiryMonth: 12,
      expiryYear: 2029,
      holderName: 'John Doe',
    );

    test('success', () async {
      final repo = FakeCardRepository();
      final cubit = AddCardCubit(cardUseCase: CardUseCase(repo));
      await cubit.addCard(params);
      expect(repo.added.single, same(params));
      expect(cubit.state.apiStatus, ApiStatus.success);
    });

    test('error', () async {
      final repo = FakeCardRepository()
        ..failure = const BadRequestException('Your card was declined.');
      final cubit = AddCardCubit(cardUseCase: CardUseCase(repo));
      await cubit.addCard(params);
      expect(cubit.state.apiStatus, ApiStatus.error);
      expect(cubit.state.errorMessage, 'Your card was declined.');
    });

    test('params never print the card number or CVC', () {
      expect('$params', isNot(contains('4242')));
      expect('$params', isNot(contains('123')));
    });
  });
}
