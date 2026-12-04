import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/entities/cancellation_quote.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_entity.dart';

/// Cancel Ride: the server's cancellation preview, then the cancel call.
@immutable
class CancelTripState extends Equatable {
  const CancelTripState({
    this.quote,
    this.quoteStatus = ApiStatus.initial,
    this.cancelStatus = ApiStatus.initial,
    this.booking,
    this.errorMessage,
    this.successMessage,
  });

  /// What cancelling costs now (null until loaded).
  final CancellationQuote? quote;
  final ApiStatus quoteStatus;
  final ApiStatus cancelStatus;

  /// The cancelled booking the server returned (null until cancelled).
  final BookingEntity? booking;

  /// [booking] as a trip, with its refund and fee (null until cancelled).
  TripEntity? get cancelledTrip => switch (booking) {
    final b? => TripModel.fromBooking(b),
    null => null,
  };

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  CancelTripState copyWith({
    CancellationQuote? quote,
    ApiStatus? quoteStatus,
    ApiStatus? cancelStatus,
    BookingEntity? booking,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
  }) => CancelTripState(
    quote: quote ?? this.quote,
    quoteStatus: quoteStatus ?? this.quoteStatus,
    cancelStatus: cancelStatus ?? this.cancelStatus,
    booking: booking ?? this.booking,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    successMessage: successMessage ?? this.successMessage,
  );

  @override
  List<Object?> get props => [
    quote,
    quoteStatus,
    cancelStatus,
    booking,
    errorMessage,
    successMessage,
  ];
}
