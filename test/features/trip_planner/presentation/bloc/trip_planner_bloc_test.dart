import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:trip_planner/core/constants/app_strings.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/connection.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/geo_point.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/trip_route.dart';
import 'package:trip_planner/features/trip_planner/domain/usecases/find_cheapest_route.dart';
import 'package:trip_planner/features/trip_planner/domain/usecases/get_trip_data.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_bloc.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_event.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_state.dart';

// Mock dependencies
class MockGetTripData extends Mock implements GetTripData {}

class MockFindCheapestRoute extends Mock implements FindCheapestRoute {}

void main() {
  late MockGetTripData mockGetTripData;
  late MockFindCheapestRoute mockFindCheapestRoute;

  // Test data
  const chennai = City(name: 'Chennai', imageUrl: '');

  const bangalore = City(name: 'Bangalore', imageUrl: '');

  const connection = Connection(
    from: 'Chennai',
    to: 'Bangalore',
    price: 1500,
    fromCoordinates: GeoPoint(latitude: 13.0827, longitude: 80.2707),
    toCoordinates: GeoPoint(latitude: 12.9716, longitude: 77.5946),
  );

  const route = TripRoute(legs: [connection], totalPrice: 1500);

  setUp(() {
    mockGetTripData = MockGetTripData();
    mockFindCheapestRoute = MockFindCheapestRoute();
  });

  TripPlannerBloc buildBloc() {
    return TripPlannerBloc(
      getTripData: mockGetTripData,
      findCheapestRoute: mockFindCheapestRoute,
    );
  }

  group('TripPlannerBloc Tests', () {
    // 1. Initial state
    test('initial state should be correct', () async {
      final bloc = buildBloc();

      expect(bloc.state.dataStatus, DataStatus.initial);
      expect(bloc.state.routeStatus, RouteStatus.idle);
      expect(bloc.state.cities, isEmpty);
      expect(bloc.state.connections, isEmpty);
      expect(bloc.state.routes, isEmpty);

      await bloc.close();
    });

    // 2. Load API data successfully
    blocTest<TripPlannerBloc, TripPlannerState>(
      'emits loading and success when trip data loads',
      build: () {
        when(() => mockGetTripData()).thenAnswer(
          (_) async => const TripData(
            cities: [chennai, bangalore],
            connections: [connection],
          ),
        );

        return buildBloc();
      },
      act: (bloc) {
        bloc.add(const LoadTripPlanner());
      },
      expect: () => [
        isA<TripPlannerState>().having(
          (state) => state.dataStatus,
          'dataStatus',
          DataStatus.loading,
        ),
        isA<TripPlannerState>()
            .having(
              (state) => state.dataStatus,
              'dataStatus',
              DataStatus.success,
            )
            .having((state) => state.cities.length, 'cities count', 2)
            .having(
              (state) => state.connections.length,
              'connections count',
              1,
            ),
      ],
      verify: (_) {
        verify(() => mockGetTripData()).called(1);
      },
    );

    // 3. API failure
    blocTest<TripPlannerBloc, TripPlannerState>(
      'emits failure when trip data API throws exception',
      build: () {
        when(() => mockGetTripData()).thenThrow(Exception('Network error'));

        return buildBloc();
      },
      act: (bloc) {
        bloc.add(const LoadTripPlanner());
      },
      expect: () => [
        isA<TripPlannerState>().having(
          (state) => state.dataStatus,
          'dataStatus',
          DataStatus.loading,
        ),
        isA<TripPlannerState>()
            .having(
              (state) => state.dataStatus,
              'dataStatus',
              DataStatus.failure,
            )
            .having(
              (state) => state.routeStatus,
              'routeStatus',
              RouteStatus.failure,
            )
            .having((state) => state.errorMessage, 'errorMessage', isNotNull),
      ],
    );

    // 4. Departure city selection
    blocTest<TripPlannerBloc, TripPlannerState>(
      'updates departure city',
      build: buildBloc,
      act: (bloc) {
        bloc.add(const DepartureCityChanged('Chennai'));
      },
      expect: () => [
        isA<TripPlannerState>().having(
          (state) => state.departureCity,
          'departureCity',
          'Chennai',
        ),
      ],
    );

    // 5. Destination city selection
    blocTest<TripPlannerBloc, TripPlannerState>(
      'updates destination city',
      build: buildBloc,
      act: (bloc) {
        bloc.add(const DestinationCityChanged('Bangalore'));
      },
      expect: () => [
        isA<TripPlannerState>().having(
          (state) => state.destinationCity,
          'destinationCity',
          'Bangalore',
        ),
      ],
    );

    // 6. Clear departure city
    blocTest<TripPlannerBloc, TripPlannerState>(
      'clears departure city when null is selected',
      seed: () => const TripPlannerState(
        departureCity: 'Chennai',
        destinationCity: 'Bangalore',
      ),
      build: buildBloc,
      act: (bloc) {
        bloc.add(const DepartureCityChanged(null));
      },
      expect: () => [
        isA<TripPlannerState>()
            .having((state) => state.departureCity, 'departureCity', isNull)
            .having(
              (state) => state.destinationCity,
              'destinationCity',
              'Bangalore',
            )
            .having(
              (state) => state.routeStatus,
              'routeStatus',
              RouteStatus.idle,
            ),
      ],
    );

    // 7. Search without selecting cities
    blocTest<TripPlannerBloc, TripPlannerState>(
      'emits failure when searching without selecting both cities',
      build: buildBloc,
      act: (bloc) {
        bloc.add(const SearchRoute());
      },
      expect: () => [
        isA<TripPlannerState>()
            .having(
              (state) => state.routeStatus,
              'routeStatus',
              RouteStatus.failure,
            )
            .having(
              (state) => state.errorMessage,
              'errorMessage',
              AppStrings.selectBothCities,
            ),
      ],
      verify: (_) {
        verifyNever(
          () => mockFindCheapestRoute(
            connections: any(named: 'connections'),
            departure: any(named: 'departure'),
            destination: any(named: 'destination'),
          ),
        );
      },
    );

    // 8. Successful route search
    blocTest<TripPlannerBloc, TripPlannerState>(
      'emits searching and found when a route exists',
      seed: () => const TripPlannerState(
        departureCity: 'Chennai',
        destinationCity: 'Bangalore',
        connections: [connection],
      ),
      build: () {
        when(
          () => mockFindCheapestRoute(
            connections: [connection],
            departure: 'Chennai',
            destination: 'Bangalore',
          ),
        ).thenReturn([route]);

        return buildBloc();
      },
      act: (bloc) {
        bloc.add(const SearchRoute());
      },
      expect: () => [
        isA<TripPlannerState>().having(
          (state) => state.routeStatus,
          'routeStatus',
          RouteStatus.searching,
        ),
        isA<TripPlannerState>()
            .having(
              (state) => state.routeStatus,
              'routeStatus',
              RouteStatus.found,
            )
            .having((state) => state.routes.length, 'routes count', 1)
            .having(
              (state) => state.routes.first.totalPrice,
              'total price',
              1500,
            ),
      ],
      verify: (_) {
        verify(
          () => mockFindCheapestRoute(
            connections: [connection],
            departure: 'Chennai',
            destination: 'Bangalore',
          ),
        ).called(1);
      },
    );

    // 9. No route available
    blocTest<TripPlannerBloc, TripPlannerState>(
      'emits notFound when no route is available',
      seed: () => const TripPlannerState(
        departureCity: 'Chennai',
        destinationCity: 'Bangalore',
      ),
      build: () {
        when(
          () => mockFindCheapestRoute(
            connections: const <Connection>[],
            departure: 'Chennai',
            destination: 'Bangalore',
          ),
        ).thenReturn([]);

        return buildBloc();
      },
      act: (bloc) {
        bloc.add(const SearchRoute());
      },
      expect: () => [
        isA<TripPlannerState>().having(
          (state) => state.routeStatus,
          'routeStatus',
          RouteStatus.searching,
        ),
        isA<TripPlannerState>().having(
          (state) => state.routeStatus,
          'routeStatus',
          RouteStatus.notFound,
        ),
      ],
    );

    // 10. Route calculation exception
    blocTest<TripPlannerBloc, TripPlannerState>(
      'emits failure when route calculation throws exception',
      seed: () => const TripPlannerState(
        departureCity: 'Chennai',
        destinationCity: 'Bangalore',
      ),
      build: () {
        when(
          () => mockFindCheapestRoute(
            connections: const <Connection>[],
            departure: 'Chennai',
            destination: 'Bangalore',
          ),
        ).thenThrow(Exception('Route calculation failed'));

        return buildBloc();
      },
      act: (bloc) {
        bloc.add(const SearchRoute());
      },
      expect: () => [
        isA<TripPlannerState>().having(
          (state) => state.routeStatus,
          'routeStatus',
          RouteStatus.searching,
        ),
        isA<TripPlannerState>()
            .having(
              (state) => state.routeStatus,
              'routeStatus',
              RouteStatus.failure,
            )
            .having((state) => state.errorMessage, 'errorMessage', isNotNull),
      ],
    );
  });
}
