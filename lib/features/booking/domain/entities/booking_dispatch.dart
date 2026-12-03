import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// Finding and assigning a booking's driver: auto-dispatch rounds, the
/// assigned driver and their payout.
@immutable
class BookingDispatch extends Equatable {
  const BookingDispatch({
    this.driverId,
    this.isDriverAllocated = false,
    this.driverAllocatedAt,
    this.driverStatus,
    this.driverStatusModifiedAt,
    this.driverAmount,
    this.driverPaymentId,
    this.isReassignDriver = false,
    this.dispatchStatus,
    this.offerExpiresAt,
    this.offeredDriverIds = const [],
    this.rejectedDriverIds = const [],
    this.round = 0,
    this.nextRoundAt,
  });

  final String? driverId;
  final bool isDriverAllocated;
  final DateTime? driverAllocatedAt;

  /// Null when the server sent an unknown value.
  final DriverStatus? driverStatus;
  final DateTime? driverStatusModifiedAt;
  final num? driverAmount;
  final String? driverPaymentId;
  final bool isReassignDriver;

  /// Null when the server sent an unknown value.
  final DispatchStatus? dispatchStatus;
  final DateTime? offerExpiresAt;
  final List<String> offeredDriverIds;
  final List<String> rejectedDriverIds;
  final int round;
  final DateTime? nextRoundAt;

  @override
  List<Object?> get props => [
    driverId,
    isDriverAllocated,
    driverAllocatedAt,
    driverStatus,
    driverStatusModifiedAt,
    driverAmount,
    driverPaymentId,
    isReassignDriver,
    dispatchStatus,
    offerExpiresAt,
    offeredDriverIds,
    rejectedDriverIds,
    round,
    nextRoundAt,
  ];
}
