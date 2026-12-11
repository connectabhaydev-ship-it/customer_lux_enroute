import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the rating feature (`lib/features/rating`). Every value starts with `rating_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class RatingWidgetKeys {
  const RatingWidgetKeys._();

  // ══ Feature: Rating

  // ── Screen: Rate Driver | lib/features/rating/presentation/screens/rate_driver_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-10
  static const page = ValueKey<String>('rating_rateDriver_page');

  /// App bar: "Rate your driver" | AppAppBar | read | added 2026-12-10
  static const appBar = ValueKey<String>('rating_rateDriver_appBar');

  /// "Skip" | AppTextLink | tap | added 2026-12-10
  static const skipLink = ValueKey<String>('rating_rateDriver_skipLink');

  /// "Your ride is complete!" | Text | read | added 2026-12-10
  static const titleText = ValueKey<String>('rating_rateDriver_titleText');

  /// "Booked on: …" | Text | read | added 2026-12-10
  static const bookedOnText = ValueKey<String>(
    'rating_rateDriver_bookedOnText',
  );

  /// Stars | AppRatingBar | tap | added 2026-12-10
  static const ratingBar = ValueKey<String>('rating_rateDriver_ratingBar');

  /// Driver photo, name and rating | AppPersonHeader | read | added 2026-12-10
  static const driverHeader = ValueKey<String>(
    'rating_rateDriver_driverHeader',
  );

  /// Feedback question by question id | AppChip | tap | added 2026-12-10
  static ValueKey<String> questionChip(String questionId) =>
      ValueKey<String>('rating_rateDriver_questionChip_$questionId');

  /// Tip chip by option name (five, ten, fifteen, other) | AppChip | tap | added 2026-12-10
  static ValueKey<String> tipChip(String option) =>
      ValueKey<String>('rating_rateDriver_tipChip_$option');

  /// Custom tip amount (after "Other") | CustomFormField | type | added 2026-12-10
  static const tipAmountField = ValueKey<String>(
    'rating_rateDriver_tipAmountField',
  );

  /// Feedback and suggestion | CustomFormField | type | added 2026-12-10
  static const remarksField = ValueKey<String>(
    'rating_rateDriver_remarksField',
  );

  /// "Submit" | AppButton | tap | added 2026-12-10
  static const submitButton = ValueKey<String>(
    'rating_rateDriver_submitButton',
  );

  // ── Screen: Retry Tip | lib/features/rating/presentation/widgets/retry_tip_sheet.dart
  /// Sheet root | RetryTipSheet | wait | added 2026-12-11
  static const retryTipSheet = ValueKey<String>('rating_retryTip_sheet');

  /// Tip amount (starts on the failed tip) | CustomFormField | type | added 2026-12-11
  static const retryTipAmountField = ValueKey<String>(
    'rating_retryTip_amountField',
  );

  /// "Add card" | AppTextLink | tap | added 2026-12-11
  static const retryTipAddCardLink = ValueKey<String>(
    'rating_retryTip_addCardLink',
  );

  /// Saved card by card id | AppTile | tap | added 2026-12-11
  static ValueKey<String> retryTipCardTile(String cardId) =>
      ValueKey<String>('rating_retryTip_cardTile_$cardId');

  /// "The card used for this ride will be charged" (no saved cards) | Text | read | added 2026-12-11
  static const retryTipRideCardText = ValueKey<String>(
    'rating_retryTip_rideCardText',
  );

  /// "Pay Tip" | AppButton | tap | added 2026-12-11
  static const retryTipPayButton = ValueKey<String>(
    'rating_retryTip_payButton',
  );
}
