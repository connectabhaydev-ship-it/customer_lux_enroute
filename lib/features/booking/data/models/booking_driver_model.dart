import 'package:meta/meta.dart';

import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/booking_driver.dart';

/// JSON mapping for [BookingDriver] (`driverDetails`, API and cache).
@immutable
class BookingDriverModel extends BookingDriver {
  const BookingDriverModel({
    super.id,
    super.fullName,
    super.mobile,
    super.email,
    super.profilePicUrl,
    super.vehicleRegistrationNumber,
    super.vehiclePlateNumber,
    super.vehicleMakerType,
    super.currentLocation,
    super.currentLocationUpdatedAt,
    super.avgRating,
  });

  /// Null for a missing or empty map (no driver assigned yet).
  static BookingDriverModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    if (json == null || json.isEmpty) return null;
    return BookingDriverModel(
      id: JsonUtils.toText(json['driverId']) ?? JsonUtils.toText(json['_id']),
      fullName: JsonUtils.toText(json['fullName']),
      mobile: JsonUtils.toText(json['mobile']),
      email: JsonUtils.toText(json['email']),
      profilePicUrl: JsonUtils.toText(json['profilePic']),
      vehicleRegistrationNumber: JsonUtils.toText(
        json['vehicleRegistrationNumber'],
      ),
      vehiclePlateNumber: JsonUtils.toText(json['vehiclePlateNumber']),
      vehicleMakerType: JsonUtils.toText(json['vehicleMakerType']),
      currentLocation: GeoPoint.fromLatLng(json['currentLocation']),
      currentLocationUpdatedAt: JsonUtils.fromEpochSeconds(
        json['currentLocationUpdatedAt'],
      ),
      avgRating: JsonUtils.toNum(json['avgRating']),
    );
  }

  factory BookingDriverModel.fromEntity(BookingDriver d) => BookingDriverModel(
    id: d.id,
    fullName: d.fullName,
    mobile: d.mobile,
    email: d.email,
    profilePicUrl: d.profilePicUrl,
    vehicleRegistrationNumber: d.vehicleRegistrationNumber,
    vehiclePlateNumber: d.vehiclePlateNumber,
    vehicleMakerType: d.vehicleMakerType,
    currentLocation: d.currentLocation,
    currentLocationUpdatedAt: d.currentLocationUpdatedAt,
    avgRating: d.avgRating,
  );

  /// Same shape as the API, so [fromJson] reads it back.
  Map<String, dynamic> toJson() => {
    'driverId': id,
    'fullName': fullName,
    'mobile': mobile,
    'email': email,
    'profilePic': profilePicUrl,
    'vehicleRegistrationNumber': vehicleRegistrationNumber,
    'vehiclePlateNumber': vehiclePlateNumber,
    'vehicleMakerType': vehicleMakerType,
    'currentLocation': currentLocation?.toLatLng(),
    'currentLocationUpdatedAt': switch (currentLocationUpdatedAt) {
      final at? => JsonUtils.toEpochSeconds(at),
      null => null,
    },
    'avgRating': avgRating,
  };
}
