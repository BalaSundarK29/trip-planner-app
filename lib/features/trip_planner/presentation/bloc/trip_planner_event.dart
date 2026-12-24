import 'package:equatable/equatable.dart';

sealed class TripPlannerEvent extends Equatable {
  const TripPlannerEvent();

  @override
  List<Object?> get props => [];
}

final class LoadTripPlanner extends TripPlannerEvent {
  const LoadTripPlanner();
}

final class RefreshTripPlanner extends TripPlannerEvent {
  const RefreshTripPlanner();
}

final class DepartureCityChanged extends TripPlannerEvent {
  const DepartureCityChanged(this.city);
  final String? city;

  @override
  List<Object?> get props => [city];
}

final class DestinationCityChanged extends TripPlannerEvent {
  const DestinationCityChanged(this.city);
  final String? city;

  @override
  List<Object?> get props => [city];
}

final class SearchRoute extends TripPlannerEvent {
  const SearchRoute();
}
