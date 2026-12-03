import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// The rider of a booking (`userDetails` in the booking list).
@immutable
class BookingRider extends Equatable {
  const BookingRider({
    this.id,
    this.firstName,
    this.mobile,
    this.email,
    this.profilePicUrl,
    this.avgRating,
  });

  /// `userId` (also sent as `_id`).
  final String? id;
  final String? firstName;
  final String? mobile;
  final String? email;
  final String? profilePicUrl;
  final num? avgRating;

  @override
  List<Object?> get props => [
    id,
    firstName,
    mobile,
    email,
    profilePicUrl,
    avgRating,
  ];
}
