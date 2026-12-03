import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/services/location_service/base_location_service.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../auth/domain/use_cases/auth_use_case.dart';
import '../../data/models/saved_place_model.dart';
import 'home_state.dart';

/// Home tab: the user's first name (from the session) and saved places
/// (cached so the tab opens with the last data).
class HomeCubit extends HydratedCubit<HomeState> {
  HomeCubit({
    required AuthUseCase authUseCase,
    required BaseLocationService locationService,
    HomeState? initialState,
  }) : _location = locationService,
       super(initialState ?? const HomeState()) {
    // The name comes from the session, never from the cache.
    emit(state.copyWith(firstName: _firstName(authUseCase)));
  }

  final BaseLocationService _location;

  /// Centres the map on the customer once (asks for the location
  /// permission).
  Future<void> locate() async {
    if (state.location == null) await focus();
  }

  /// The map's focus button: reads the position again and moves the pin.
  Future<GeoPoint?> focus() async {
    final point = await _location.currentLocation();
    if (point != null && !isClosed) emit(state.copyWith(location: point));
    return point;
  }

  static String _firstName(AuthUseCase authUseCase) {
    final name = authUseCase.currentUser?.fullName.trim() ?? '';
    return name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
  }

  // TODO(places): load saved places from the places API once it's available
  // (silent refresh: keep the shown places on failure).

  @override
  HomeState? fromJson(Map<String, dynamic> json) {
    try {
      final places = [
        for (final item in json['savedPlaces'] as List? ?? const [])
          SavedPlaceModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
      return HomeState(savedPlaces: places);
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(HomeState state) => {
    'savedPlaces': [
      for (final p in state.savedPlaces) SavedPlaceModel.fromEntity(p).toJson(),
    ],
  };
}
