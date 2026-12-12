import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../location_service/geo_point.dart';

/// A chosen place: short [name] ("Grand Central Terminal" / "203"), full
/// [address] and its [point] on the map.
@immutable
class PlaceAddress extends Equatable {
  const PlaceAddress({
    required this.name,
    required this.address,
    required this.point,
    this.placeId,
  });

  factory PlaceAddress.fromJson(Map<String, dynamic> json) => PlaceAddress(
    name: json['name'] as String,
    address: json['address'] as String,
    point: GeoPoint.fromJson(json['point'] as Map<String, dynamic>),
    placeId: json['placeId'] as String?,
  );

  final String name;
  final String address;
  final GeoPoint point;

  /// Provider id (Google place id, saved place id); null for a map pin.
  final String? placeId;

  /// "203, Phase 8B, Sector 74" — name and address in one line. The name is
  /// left out when the address already starts with it ("Sector 70" +
  /// "Sector 70, Mohali" → "Sector 70, Mohali").
  String get label {
    if (name.isEmpty) return address;
    if (address.isEmpty) return name;
    final repeats = address.toLowerCase().startsWith(name.toLowerCase());
    return repeats ? address : '$name, $address';
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'point': point.toJson(),
    'placeId': placeId,
  };

  @override
  List<Object?> get props => [name, address, point, placeId];
}
