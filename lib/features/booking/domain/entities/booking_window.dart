import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// How far ahead a pickup can be scheduled
/// (`GET /api/booking/valid/time/range`).
@immutable
class BookingWindow extends Equatable {
  const BookingWindow({required this.earliest, required this.latest});

  /// No sooner than this from now.
  final Duration earliest;

  /// No later than this from now.
  final Duration latest;

  @override
  List<Object?> get props => [earliest, latest];
}
