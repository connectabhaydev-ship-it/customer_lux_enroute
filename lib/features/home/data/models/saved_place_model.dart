import 'package:meta/meta.dart';

import '../../domain/entities/saved_place_entity.dart';

/// JSON mapping for [SavedPlaceEntity] (API and HydratedBloc cache).
@immutable
class SavedPlaceModel extends SavedPlaceEntity {
  const SavedPlaceModel({
    required super.id,
    required super.name,
    required super.address,
  });

  factory SavedPlaceModel.fromJson(Map<String, dynamic> json) =>
      SavedPlaceModel(
        id: '${json['id'] ?? ''}',
        name: json['name'] as String? ?? '',
        address: json['address'] as String? ?? '',
      );

  factory SavedPlaceModel.fromEntity(SavedPlaceEntity entity) =>
      SavedPlaceModel(
        id: entity.id,
        name: entity.name,
        address: entity.address,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'address': address};
}
