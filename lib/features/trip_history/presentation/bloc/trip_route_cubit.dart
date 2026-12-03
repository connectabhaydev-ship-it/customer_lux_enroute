import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/maps_service/maps_service.dart';

/// The driving route between a trip's pickup and drop-off, cached per trip
/// ([id]) so trip details and cancel ride fetch it once.
class TripRouteCubit extends HydratedCubit<List<GeoPoint>> {
  TripRouteCubit({required this.tripId, required BaseMapsService mapsService})
    : _maps = mapsService,
      super(const []);

  final String tripId;
  final BaseMapsService _maps;

  static const _tag = 'TripRoute';

  @override
  String get id => tripId;

  /// Fetches the route unless it is cached; a failure keeps the pins only.
  Future<void> load(GeoPoint? pickup, GeoPoint? dropOff) async {
    if (state.isNotEmpty || pickup == null || dropOff == null) return;
    try {
      final route = await _maps.route(pickup, dropOff);
      if (!isClosed) emit(route);
    } on Object catch (e, s) {
      AppLogger.warning('Route failed', tag: _tag, error: e, stackTrace: s);
    }
  }

  @override
  List<GeoPoint>? fromJson(Map<String, dynamic> json) {
    final points = json['route'];
    if (points is! List) return null;
    try {
      return [
        for (final p in points)
          GeoPoint.fromJson(Map<String, dynamic>.from(p as Map)),
      ];
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(List<GeoPoint> state) => {
    'route': [for (final p in state) p.toJson()],
  };
}
