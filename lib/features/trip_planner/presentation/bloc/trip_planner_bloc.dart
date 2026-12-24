import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/usecases/find_cheapest_route.dart';
import '../../domain/usecases/get_trip_data.dart';
import 'trip_planner_event.dart';
import 'trip_planner_state.dart';

class TripPlannerBloc extends Bloc<TripPlannerEvent, TripPlannerState> {
  TripPlannerBloc({
    required this._getTripData,
    required this._findCheapestRoute,
  }) : super(const TripPlannerState()) {
    on<LoadTripPlanner>(_onLoad);
    on<RefreshTripPlanner>(_onLoad);
    on<DepartureCityChanged>(_onDepartureChanged);
    on<DestinationCityChanged>(_onDestinationChanged);
    on<SearchRoute>(_onSearch);
  }

  final GetTripData _getTripData;
  final FindCheapestRoute _findCheapestRoute;

  Future<void> _onLoad(
    TripPlannerEvent event,
    Emitter<TripPlannerState> emit,
  ) async {
    emit(
      state.copyWith(
        dataStatus: DataStatus.loading,
        routeStatus: RouteStatus.idle,
        clearRoute: true,
        clearError: true,
      ),
    );

    try {
      final data = await _getTripData();

      // No cities means there is nothing to select.
      if (data.cities.isEmpty) {
        emit(
          state.copyWith(
            dataStatus: DataStatus.success,
            routeStatus: RouteStatus.idle,
            cities: data.cities,
            connections: data.connections,
            clearDeparture: true,
            clearDestination: true,
            clearRoute: true,
            clearError: true,
          ),
        );
        return;
      }

      // Preserve selections that still exist after refresh.
      final currentDeparture =
          data.cities.any((city) => city.name == state.departureCity)
          ? state.departureCity
          : null;

      final currentDestination =
          data.cities.any((city) => city.name == state.destinationCity)
          ? state.destinationCity
          : null;

      emit(
        state.copyWith(
          dataStatus: DataStatus.success,
          routeStatus: RouteStatus.idle,
          cities: data.cities,
          connections: data.connections,
          departureCity: currentDeparture,
          destinationCity: currentDestination,
          clearDeparture: currentDeparture == null,
          clearDestination: currentDestination == null,
          clearRoute: true,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          dataStatus: DataStatus.failure,
          routeStatus: RouteStatus.failure,
          errorMessage: error.toString(),
          clearRoute: true,
        ),
      );
    }
  }

  void _onDepartureChanged(
    DepartureCityChanged event,
    Emitter<TripPlannerState> emit,
  ) {
    emit(
      state.copyWith(
        departureCity: event.city,
        clearDeparture: event.city == null,
        routeStatus: RouteStatus.idle,
        clearRoute: true,
        clearError: true,
      ),
    );
  }

  void _onDestinationChanged(
    DestinationCityChanged event,
    Emitter<TripPlannerState> emit,
  ) {
    emit(
      state.copyWith(
        destinationCity: event.city,
        clearDestination: event.city == null,
        routeStatus: RouteStatus.idle,
        clearRoute: true,
        clearError: true,
      ),
    );
  }

  void _onSearch(SearchRoute event, Emitter<TripPlannerState> emit) {
    if (!state.hasValidSelection) {
      emit(
        state.copyWith(
          routeStatus: RouteStatus.failure,
          errorMessage: AppStrings.selectBothCities,
          clearRoute: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        routeStatus: RouteStatus.searching,
        clearRoute: true,
        clearError: true,
      ),
    );

    try {
      final routes = _findCheapestRoute(
        connections: state.connections,
        departure: state.departureCity!,
        destination: state.destinationCity!,
      );

      if (routes.isEmpty) {
        emit(
          state.copyWith(routeStatus: RouteStatus.notFound, clearRoute: true),
        );
        return;
      }

      emit(
        state.copyWith(
          routeStatus: RouteStatus.found,
          routes: routes,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          routeStatus: RouteStatus.failure,
          errorMessage: error.toString(),
          clearRoute: true,
        ),
      );
    }
  }
}
