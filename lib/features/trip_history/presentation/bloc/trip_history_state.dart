import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/trip_entity.dart';

@immutable
class TripHistoryState extends Equatable {
  const TripHistoryState({this.upcoming = const [], this.past = const []});

  final List<TripEntity> upcoming;
  final List<TripEntity> past;

  @override
  List<Object?> get props => [upcoming, past];
}
