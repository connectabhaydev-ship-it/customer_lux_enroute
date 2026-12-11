import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/network/network.dart';
import '../../../auth/domain/use_cases/auth_use_case.dart';
import '../../../profile/domain/entities/payment_method_entity.dart';
import '../../../profile/domain/use_cases/card_use_case.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/create_booking_params.dart';
import '../../domain/use_cases/booking_updates_use_case.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'ride_summary_state.dart';

/// Ride Summary: loads the rider's cards (the default selected), then
/// Continue books the vehicle on the selected card. A booking the server
/// returns as `cancelled` means the fare couldn't be held on the card; a
/// held booking's drop-off is saved for Choose Location's suggestions, and
/// the booking is published on [BookingUpdatesUseCase] so Trip History's
/// Upcoming list shows it at once, without reloading the list.
// cache: off — booking is a payment; CardRepository stores the cards securely
class RideSummaryCubit extends Cubit<RideSummaryState> {
  RideSummaryCubit({
    required BookingUseCase bookingUseCase,
    required BookingUpdatesUseCase bookingUpdates,
    required CardUseCase cardUseCase,
    required AuthUseCase authUseCase,
  }) : _bookings = bookingUseCase,
       _updates = bookingUpdates,
       _cards = cardUseCase,
       _auth = authUseCase,
       super(const RideSummaryState());

  final BookingUseCase _bookings;
  final BookingUpdatesUseCase _updates;
  final CardUseCase _cards;
  final AuthUseCase _auth;

  /// The signed-in rider's name, the customer name's starting text.
  String get customerName => _auth.currentUser?.fullName ?? '';

  Future<void> loadCards() async {
    if (state.cardsStatus.isLoading) return;
    // Already in memory: shown at once, with no skeleton.
    final stored = _cards.storedCards;
    if (stored != null) return _showCards(stored);
    emit(state.copyWith(cardsStatus: ApiStatus.loading, clearError: true));
    final result = await _cards.getCards();
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(cardsStatus: ApiStatus.error, errorMessage: _message(e)),
      ),
      _showCards,
    );
  }

  void _showCards(List<PaymentMethodEntity> cards) => emit(
    state.copyWith(
      cards: cards.defaultFirst,
      cardsStatus: ApiStatus.success,
      selectedCardId:
          state.selectedCardId ??
          cards.where((c) => c.isDefault).firstOrNull?.id ??
          cards.firstOrNull?.id,
    ),
  );

  /// A card saved from Add Card: shown first and selected (no refetch);
  /// reloads when the response had no card.
  Future<void> cardAdded(PaymentMethodEntity? card) async {
    if (card == null) return loadCards();
    emit(
      state.copyWith(
        cards: state.cards.withAdded(card),
        selectedCardId: card.id,
      ),
    );
  }

  void selectCard(String id) => emit(state.copyWith(selectedCardId: id));

  /// Creates the booking with the Ride Summary customer name and note.
  Future<void> book(
    BookingDraft draft, {
    required String vehicleId,
    required String customerName,
    required String note,
  }) async {
    if (state.bookingStatus.isLoading) return;
    final cardId = state.selectedCardId;
    if (cardId == null) {
      return emit(
        state.copyWith(
          bookingStatus: ApiStatus.error,
          errorMessage: appL10n.kAddCardToBook,
        ),
      );
    }
    emit(state.copyWith(bookingStatus: ApiStatus.loading, clearError: true));
    final result = await _bookings.createBooking(
      CreateBookingParams(
        draft: draft.copyWith(note: note, meetAndGreetName: customerName),
        vehicleId: vehicleId,
        cardId: cardId,
      ),
    );
    if (isClosed) return;
    final (failure, created) = result.fold(
      (e) => (e, null),
      (created) => (null, created),
    );
    if (created == null) {
      return emit(
        state.copyWith(
          bookingStatus: ApiStatus.error,
          errorMessage: failure == null ? null : _message(failure),
        ),
      );
    }
    final booking = created.booking;
    if (booking.status?.isCancelled ?? false) {
      return emit(
        state.copyWith(
          bookingStatus: ApiStatus.error,
          errorMessage: appL10n.kCardHoldFailed,
        ),
      );
    }
    // Booked: Trip History's Upcoming list adds it from the response.
    _updates.publish(booking);
    // Its drop-off becomes a Choose Location suggestion.
    final dropOff = draft.dropOff;
    if (dropOff != null) await _bookings.saveRecentDropOff(dropOff);
    if (isClosed) return;
    emit(state.copyWith(bookingStatus: ApiStatus.success, booking: booking));
  }

  /// Null for a cancelled request (nothing to show).
  static String? _message(Exception e) =>
      e is RequestCancelledException ? null : e.toString();
}
