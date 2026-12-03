import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'booking_draft.dart';

/// Book Now: the trip, the chosen vehicle and the card to charge.
@immutable
class CreateBookingParams extends Equatable {
  const CreateBookingParams({
    required this.draft,
    required this.vehicleId,
    required this.cardId,
  });

  final BookingDraft draft;
  final String vehicleId;
  final String cardId;

  @override
  List<Object?> get props => [draft, vehicleId, cardId];
}
