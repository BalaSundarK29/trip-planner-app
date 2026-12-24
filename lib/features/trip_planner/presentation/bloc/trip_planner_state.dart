import 'package:equatable/equatable.dart';

import '../../domain/entities/city.dart';
import '../../domain/entities/connection.dart';
import '../../domain/entities/trip_route.dart';

enum DataStatus { initial, loading, success, failure }

enum RouteStatus { idle, searching, found, notFound, failure }

class TripPlannerState extends Equatable {
  const TripPlannerState({
    this.dataStatus = DataStatus.initial,
    this.routeStatus = RouteStatus.idle,
    this.cities = const [],
    this.connections = const [],
    this.departureCity,
    this.destinationCity,
    this.routes = const [],
    this.errorMessage,
  });

  final DataStatus dataStatus;
  final RouteStatus routeStatus;
  final List<City> cities;
  final List<Connection> connections;
  final String? departureCity;
  final String? destinationCity;
  final List<TripRoute> routes;
  final String? errorMessage;

  bool get hasValidSelection {
    final departure = departureCity?.trim();
    final destination = destinationCity?.trim();

    return departure != null &&
        destination != null &&
        departure.isNotEmpty &&
        destination.isNotEmpty &&
        departure != destination;
  }

  TripPlannerState copyWith({
    DataStatus? dataStatus,
    RouteStatus? routeStatus,
    List<City>? cities,
    List<Connection>? connections,
    String? departureCity,
    String? destinationCity,
    List<TripRoute>? routes,
    String? errorMessage,
    bool clearDeparture = false,
    bool clearDestination = false,
    bool clearRoute = false,
    bool clearError = false,
  }) {
    return TripPlannerState(
      dataStatus: dataStatus ?? this.dataStatus,
      routeStatus: routeStatus ?? this.routeStatus,
      cities: cities ?? this.cities,
      connections: connections ?? this.connections,
      departureCity: clearDeparture
          ? null
          : departureCity ?? this.departureCity,
      destinationCity: clearDestination
          ? null
          : destinationCity ?? this.destinationCity,
      routes: clearRoute ? const [] : routes ?? this.routes,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    dataStatus,
    routeStatus,
    cities,
    connections,
    departureCity,
    destinationCity,
    routes,
    errorMessage,
  ];
}
