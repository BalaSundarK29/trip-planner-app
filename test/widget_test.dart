import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trip_planner/core/constants/app_strings.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/connection.dart';
import 'package:trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';
import 'package:trip_planner/features/trip_planner/domain/usecases/find_cheapest_route.dart';
import 'package:trip_planner/features/trip_planner/domain/usecases/get_trip_data.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_bloc.dart';
import 'package:trip_planner/features/trip_planner/presentation/bloc/trip_planner_event.dart';
import 'package:trip_planner/features/trip_planner/presentation/screens/trip_planner_screen.dart';

class FakeRepository implements TripRepository {
  @override
  Future<List<City>> getCities() async => const [];

  @override
  Future<List<Connection>> getConnections() async => const [];
}

void main() {
  testWidgets('shows empty state when API contains no trip data', (
    tester,
  ) async {
    final bloc = TripPlannerBloc(
      getTripData: GetTripData(FakeRepository()),
      findCheapestRoute: const FindCheapestRoute(),
    );

    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: TripPlannerScreen()),
      ),
    );

    // Trigger API loading after the widget is mounted.
    bloc.add(const LoadTripPlanner());

    // Process the loading and API response frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text(AppStrings.noTripDataAvailable), findsOneWidget);
  });
}
