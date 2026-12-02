import 'package:meta/meta.dart';

// TODO(booking): remove this file (and its use in BookingRequestCubit) once
// the pickup date & time picker sets the time.
/// Sample pickup time to see the booking confirmation before the picker
/// exists. Used in debug builds only.
@immutable
abstract final class FakePickupTime {
  const FakePickupTime._();

  static final DateTime at = DateTime(2026, 10, 13, 9);
}
