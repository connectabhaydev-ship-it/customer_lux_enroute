import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/localization/l10n/app_localizations_en.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/payment_method_entity.dart';
import 'package:customer_lux_enroute/features/profile/presentation/widgets/payment_card_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  PaymentMethodEntity card({int? month, int? year}) => PaymentMethodEntity(
    id: 'c1',
    maskedCard: 'XXXX-XXXX-XXXX-4242',
    scheme: CardScheme.visa,
    expiryMonth: month,
    expiryYear: year,
  );

  test('a card row shows its expiry as MM/YY', () {
    expect(
      card(month: 3, year: 2030).rowSubtitle(l10n),
      '••••\u00A04242 · Exp 03/30',
    );
  });

  test('without an expiry the row shows the number only', () {
    expect(card().rowSubtitle(l10n), '••••\u00A04242');
  });
}
