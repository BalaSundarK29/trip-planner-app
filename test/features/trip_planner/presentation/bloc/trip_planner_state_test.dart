import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_state.dart';

void main() {
  group('TripPlannerState', () {
    test('initial state has default values', () {
      const state = TripPlannerState();

      expect(state.dataStatus, DataStatus.initial);
      expect(state.routeStatus, RouteStatus.idle);
      expect(state.cities, isEmpty);
      expect(state.connections, isEmpty);
      expect(state.routes, isEmpty);
      expect(state.hasValidSelection, false);
    });

    test('valid selection with different cities', () {
      const state = TripPlannerState(
        departureCity: 'City A',
        destinationCity: 'City B',
      );

      expect(state.hasValidSelection, true);
    });

    test('invalid selection with same cities', () {
      const state = TripPlannerState(
        departureCity: 'City A',
        destinationCity: 'City A',
      );

      expect(state.hasValidSelection, false);
    });

    test('invalid selection with whitespace', () {
      const state = TripPlannerState(
        departureCity: '   ',
        destinationCity: 'City B',
      );

      expect(state.hasValidSelection, false);
    });

    test('copyWith clears departure city', () {
      const state = TripPlannerState(
        departureCity: 'City A',
        destinationCity: 'City B',
      );

      final updated = state.copyWith(clearDeparture: true);

      expect(updated.departureCity, isNull);
      expect(updated.destinationCity, 'City B');
    });

    test('copyWith clears route and error', () {
      const state = TripPlannerState(
        routeStatus: RouteStatus.failure,
        errorMessage: 'Something went wrong',
      );

      final updated = state.copyWith(clearRoute: true, clearError: true);

      expect(updated.routes, isEmpty);
      expect(updated.errorMessage, isNull);
    });
  });
}
