import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A place the customer saved (Home, Work …), shown under "Where to?".
@immutable
class SavedPlaceEntity extends Equatable {
  const SavedPlaceEntity({
    required this.id,
    required this.name,
    required this.address,
  });

  final String id;
  final String name;
  final String address;

  @override
  List<Object?> get props => [id, name, address];
}
