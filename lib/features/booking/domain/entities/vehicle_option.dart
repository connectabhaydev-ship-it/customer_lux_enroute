import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A bookable vehicle class with its fare for the chosen route
/// (Choose your Ride).
@immutable
class VehicleOption extends Equatable {
  const VehicleOption({
    required this.id,
    required this.name,
    required this.tagline,
    required this.fare,
    required this.currencyCode,
    this.isEstimate = false,
    this.imageUrl,
  });

  final String id;

  /// "Sedan", "SUV" (from the API, shown as-is).
  final String name;

  /// "Everyday comfort" (from the API, shown as-is).
  final String tagline;
  final num fare;
  final String currencyCode;

  /// Shows "(Estimated Fare)" under the fare.
  final bool isEstimate;
  final String? imageUrl;

  @override
  List<Object?> get props => [
    id,
    name,
    tagline,
    fare,
    currencyCode,
    isEstimate,
    imageUrl,
  ];
}
