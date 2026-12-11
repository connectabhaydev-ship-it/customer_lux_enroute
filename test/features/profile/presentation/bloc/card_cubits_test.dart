import 'package:customer_lux_enroute/core/enums/enums.dart';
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

    test('stored cards show at once: no loading state, no call', () {
      final repo = FakeCardRepository()..storedCards = const [card];
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo))..load();
      expect(cubit.state.cards, const [card]);
      expect(cubit.state.isFirstLoad, isFalse);
      expect(repo.loads, 0);
    });

    test('a stored empty list shows the empty state at once', () {
      final repo = FakeCardRepository()..storedCards = const [];
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo))..load();
      expect(cubit.state.isFirstLoad, isFalse);
      expect(repo.loads, 0);
    });

    test('a failed refresh keeps the cards and reports the error', () async {
      final repo = FakeCardRepository(const [card]);
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
      await cubit.load();
      repo.failure = const FetchDataException('Offline');
      await cubit.refresh();
      expect(repo.refreshes, 1);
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

  test(
    'PaymentMethodsCubit.added puts the card first without a reload',
    () async {
      final repo = FakeCardRepository();
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
      await cubit.added(
        const PaymentMethodEntity(
          id: 'a',
          maskedCard: '**** 1111',
          isDefault: true,
        ),
      );
      await cubit.added(
        const PaymentMethodEntity(
          id: 'b',
          maskedCard: '**** 2222',
          isDefault: true,
        ),
      );
      expect(cubit.state.cards.map((c) => c.id), ['b', 'a']);
      expect(cubit.state.cards.last.isDefault, isFalse);
      expect(repo.loads, 0);
      expect(repo.defaults, isEmpty);
    },
  );

  test(
    'an added card becomes the default without a set-default call',
    () async {
      final repo = FakeCardRepository();
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
      await cubit.added(card);
      await cubit.added(other);
      expect(cubit.state.cards.map((c) => (c.id, c.isDefault)), [
        ('c2', true),
        ('c1', false),
      ]);
      expect(repo.defaults, isEmpty);
    },
  );

  test(
    'deleting the default card moves the default to the next card first',
    () async {
      final repo = FakeCardRepository(const [
        PaymentMethodEntity(id: 'c1', maskedCard: '**** 4242', isDefault: true),
        other,
      ]);
      final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
      await cubit.load();
      await cubit.remove('c1');
      expect(repo.defaults, ['c2']);
      expect(repo.deleted, ['c1']);
      expect(cubit.state.cards.single.isDefault, isTrue);
      expect(cubit.state.successAction, PaymentCardAction.remove);
    },
  );

  test('deleting the only (default) card deletes it directly', () async {
    final repo = FakeCardRepository(const [
      PaymentMethodEntity(id: 'c1', maskedCard: '**** 4242', isDefault: true),
    ]);
    final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
    await cubit.load();
    await cubit.remove('c1');
    expect(repo.unsetDefaults, isEmpty);
    expect(repo.defaults, isEmpty);
    expect(repo.deleted, ['c1']);
    expect(cubit.state.cards, isEmpty);
    expect(cubit.state.successAction, PaymentCardAction.remove);
  });

  test('a failed default switch does not delete', () async {
    final repo = FakeCardRepository(const [
      PaymentMethodEntity(id: 'c1', maskedCard: '**** 4242', isDefault: true),
      other,
    ]);
    final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
    await cubit.load();
    repo.failure = const BadRequestException('Nope');
    await cubit.remove('c1');
    expect(repo.deleted, isEmpty);
    expect(cubit.state.cards.length, 2);
    expect(cubit.state.errorMessage, 'Nope');
  });

  test('setDefault moves the flag locally and reports success', () async {
    final repo = FakeCardRepository(const [
      PaymentMethodEntity(id: 'c1', maskedCard: '**** 4242', isDefault: true),
      other,
    ]);
    final cubit = PaymentMethodsCubit(cardUseCase: CardUseCase(repo));
    await cubit.load();
    await cubit.setDefault('c2');
    expect(repo.defaults, ['c2']);
    expect(cubit.state.cards.map((c) => c.id), ['c2', 'c1']);
    expect(cubit.state.cards.map((c) => c.isDefault), [true, false]);
    expect(cubit.state.successMessage, '');
    expect(cubit.state.successAction, PaymentCardAction.setDefault);
    expect(cubit.state.defaultingId, isNull);
    expect(repo.loads, 1);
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
