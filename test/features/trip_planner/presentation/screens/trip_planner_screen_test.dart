import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trip_planner/core/constants/app_strings.dart';

import 'package:trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/connection.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/geo_point.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/trip_route.dart';

import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_bloc.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_event.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_state.dart';

import 'package:trip_planner/features/trip_planner/presentation/screens/trip_planner_screen.dart';

import 'package:trip_planner/features/trip_planner/presentation/widgets/city_autocomplete_field.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/destination_carousel.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/route_result/route_result_card.dart';

class MockTripPlannerBloc extends MockBloc<TripPlannerEvent, TripPlannerState>
    implements TripPlannerBloc {}

// -----------------------------------------------------------------------------
// Test data
// -----------------------------------------------------------------------------

const List<City> sampleCities = [
  City(name: 'City A', imageUrl: 'https://example.com/city-a.png'),
  City(name: 'City B', imageUrl: 'https://example.com/city-b.png'),
  City(name: 'City C', imageUrl: 'https://example.com/city-c.png'),
];

const List<Connection> sampleConnections = [
  Connection(
    from: 'City A',
    to: 'City B',
    price: 100,
    fromCoordinates: GeoPoint(latitude: 10, longitude: 20),
    toCoordinates: GeoPoint(latitude: 11, longitude: 21),
  ),
  Connection(
    from: 'City B',
    to: 'City C',
    price: 150,
    fromCoordinates: GeoPoint(latitude: 11, longitude: 21),
    toCoordinates: GeoPoint(latitude: 12, longitude: 22),
  ),
];

const TripRoute sampleRoute = TripRoute(
  legs: [
    Connection(
      from: 'City A',
      to: 'City B',
      price: 100,
      fromCoordinates: GeoPoint(latitude: 10, longitude: 20),
      toCoordinates: GeoPoint(latitude: 11, longitude: 21),
    ),
  ],
  totalPrice: 100,
);

// -----------------------------------------------------------------------------
// State helper
// -----------------------------------------------------------------------------

TripPlannerState createState({
  DataStatus dataStatus = DataStatus.success,
  RouteStatus routeStatus = RouteStatus.idle,
  List<City>? cities,
  List<Connection>? connections,
  String? departureCity,
  String? destinationCity,
  List<TripRoute>? routes,
  String? errorMessage,
}) {
  return TripPlannerState(
    dataStatus: dataStatus,
    routeStatus: routeStatus,
    cities: cities ?? sampleCities,
    connections: connections ?? sampleConnections,
    departureCity: departureCity,
    destinationCity: destinationCity,
    routes: routes ?? const [],
    errorMessage: errorMessage,
  );
}

// -----------------------------------------------------------------------------
// Widget test helper
// -----------------------------------------------------------------------------

Future<void> pumpScreen(WidgetTester tester, TripPlannerState state) async {
  // Increase the test viewport so that the screen's scrollable
  // content is available during widget tests.
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1.0;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final bloc = MockTripPlannerBloc();

  whenListen(bloc, const Stream<TripPlannerState>.empty(), initialState: state);

  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<TripPlannerBloc>.value(
        value: bloc,
        child: const TripPlannerScreen(),
      ),
    ),
  );

  await tester.pump();

  addTearDown(bloc.close);
}

// -----------------------------------------------------------------------------
// Finder helpers
// -----------------------------------------------------------------------------

Finder getSearchButton() {
  return find.byType(FilledButton);
}

// -----------------------------------------------------------------------------
// Widget tests
// -----------------------------------------------------------------------------

void main() {
  group('TripPlannerScreen Widget Tests', () {
    // -------------------------------------------------------------------------
    // Loading state
    // -------------------------------------------------------------------------

    testWidgets('shows loading indicator while trip data is loading', (
      tester,
    ) async {
      final state = createState(
        dataStatus: DataStatus.loading,
        cities: const [],
        connections: const [],
      );

      await pumpScreen(tester, state);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Empty state
    // -------------------------------------------------------------------------

    testWidgets('shows empty state when no cities are available', (
      tester,
    ) async {
      final state = createState(
        dataStatus: DataStatus.success,
        cities: const [],
        connections: const [],
      );

      await pumpScreen(tester, state);

      expect(find.text(AppStrings.noTripDataAvailable), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // API failure
    // -------------------------------------------------------------------------

    testWidgets('shows API error when trip data loading fails', (tester) async {
      final state = createState(
        dataStatus: DataStatus.failure,
        cities: const [],
        connections: const [],
        errorMessage: 'Unable to connect to API',
      );

      await pumpScreen(tester, state);

      expect(find.text('Unable to connect to API'), findsOneWidget);

      expect(find.text(AppStrings.retry), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Destination carousel and city fields
    // -------------------------------------------------------------------------

    testWidgets('shows destination carousel and both city fields', (
      tester,
    ) async {
      final state = createState();

      await pumpScreen(tester, state);

      expect(find.byType(DestinationCarousel), findsOneWidget);

      expect(find.byType(CityAutocompleteField), findsNWidgets(2));
    });

    // -------------------------------------------------------------------------
    // Search button disabled
    // -------------------------------------------------------------------------

    testWidgets('disables search button when cities are not selected', (
      tester,
    ) async {
      final state = createState(departureCity: null, destinationCity: null);

      await pumpScreen(tester, state);

      final button = tester.widget<FilledButton>(getSearchButton());

      expect(button.onPressed, isNull);
    });

    // -------------------------------------------------------------------------
    // Search button enabled
    // -------------------------------------------------------------------------

    testWidgets('enables search button when both cities are selected', (
      tester,
    ) async {
      final state = createState(
        departureCity: 'City A',
        destinationCity: 'City B',
      );

      await pumpScreen(tester, state);

      final button = tester.widget<FilledButton>(getSearchButton());

      expect(button.onPressed, isNotNull);
    });

    // -------------------------------------------------------------------------
    // Same departure and destination
    // -------------------------------------------------------------------------

    testWidgets('disables search when same city is selected', (tester) async {
      final state = createState(
        departureCity: 'City A',
        destinationCity: 'City A',
      );

      await pumpScreen(tester, state);

      final button = tester.widget<FilledButton>(getSearchButton());

      expect(button.onPressed, isNull);
    });

    // -------------------------------------------------------------------------
    // Empty destination
    // -------------------------------------------------------------------------

    testWidgets('disables search when destination is empty', (tester) async {
      final state = createState(departureCity: 'City A', destinationCity: null);

      await pumpScreen(tester, state);

      final button = tester.widget<FilledButton>(getSearchButton());

      expect(button.onPressed, isNull);
    });

    // -------------------------------------------------------------------------
    // No route found
    // -------------------------------------------------------------------------

    testWidgets('shows no-route message when no route is found', (
      tester,
    ) async {
      final state = createState(
        routeStatus: RouteStatus.notFound,
        departureCity: 'City A',
        destinationCity: 'City C',
      );

      await pumpScreen(tester, state);

      expect(find.text(AppStrings.noRouteFound), findsOneWidget);

      expect(find.text(AppStrings.noRouteDescription), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Route search failure
    // -------------------------------------------------------------------------

    testWidgets('shows route search error message', (tester) async {
      final state = createState(
        routeStatus: RouteStatus.failure,
        departureCity: 'City A',
        destinationCity: 'City C',
        errorMessage: 'Route calculation failed',
      );

      await pumpScreen(tester, state);

      expect(find.text('Route calculation failed'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Route found
    // -------------------------------------------------------------------------

    testWidgets('shows route result when route is found', (tester) async {
      final state = createState(
        routeStatus: RouteStatus.found,
        departureCity: 'City A',
        destinationCity: 'City B',
        routes: const [sampleRoute],
      );

      await pumpScreen(tester, state);

      expect(find.byType(RouteResultCard), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Inline API error
    // -------------------------------------------------------------------------

    testWidgets('shows inline error when data loading fails but cities exist', (
      tester,
    ) async {
      final state = createState(
        dataStatus: DataStatus.failure,
        errorMessage: 'Temporary API error',
      );

      await pumpScreen(tester, state);

      expect(find.text('Temporary API error'), findsOneWidget);

      expect(find.byType(DestinationCarousel), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Searching state
    // -------------------------------------------------------------------------

    testWidgets('shows searching indicator while route is being calculated', (
      tester,
    ) async {
      final state = createState(
        routeStatus: RouteStatus.searching,
        departureCity: 'City A',
        destinationCity: 'City B',
      );

      await pumpScreen(tester, state);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Refresh button
    // -------------------------------------------------------------------------

    testWidgets('refresh button is available', (tester) async {
      final state = createState();

      await pumpScreen(tester, state);

      expect(find.byTooltip(AppStrings.refreshData), findsOneWidget);
    });
  });
}
