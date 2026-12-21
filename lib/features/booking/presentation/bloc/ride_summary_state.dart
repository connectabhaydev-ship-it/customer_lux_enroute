import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../../profile/domain/entities/payment_method_entity.dart';
import '../../domain/entities/booking_entity.dart';

/// Ride Summary: the rider's cards (one selected) and Continue (create the booking).
@immutable
class RideSummaryState extends Equatable {
  const RideSummaryState({
    this.cards = const [],
    this.cardsStatus = ApiStatus.initial,
    this.selectedCardId,
    this.bookingStatus = ApiStatus.initial,
    this.booking,
    this.errorMessage,
  });

  final List<PaymentMethodEntity> cards;
  final ApiStatus cardsStatus;

  /// Starts on the default card.
  final String? selectedCardId;

  /// Continue (create the booking).
  final ApiStatus bookingStatus;

  /// The created booking (Continue succeeded).
  final BookingEntity? booking;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// First load with nothing to show yet: the card list is a skeleton.
  bool get loadingCards =>
      cards.isEmpty && (cardsStatus.isLoading || cardsStatus.isInitial);

  /// Loaded (or failed) with no card: the payment slot asks for one.
  bool get noCards => cards.isEmpty && !loadingCards;

  /// The card list failed and there is nothing to show: tap retries.
  bool get cardsFailed => noCards && cardsStatus.isError;

  /// Continue needs a selected card; without one it stays disabled.
  bool get canBook => !loadingCards && selectedCardId != null;

  RideSummaryState copyWith({
    List<PaymentMethodEntity>? cards,
    ApiStatus? cardsStatus,
    String? selectedCardId,
    ApiStatus? bookingStatus,
    BookingEntity? booking,
    String? errorMessage,
    bool clearError = false,
  }) => RideSummaryState(
    cards: cards ?? this.cards,
    cardsStatus: cardsStatus ?? this.cardsStatus,
    selectedCardId: selectedCardId ?? this.selectedCardId,
    bookingStatus: bookingStatus ?? this.bookingStatus,
    booking: booking ?? this.booking,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    cards,
    cardsStatus,
    selectedCardId,
    bookingStatus,
    booking,
    errorMessage,
  ];
}
