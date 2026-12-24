import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/network/dio_client.dart';
import 'features/trip_planner/data/datasources/trip_remote_data_source.dart';
import 'features/trip_planner/data/repositories/trip_repository_impl.dart';
import 'features/trip_planner/domain/usecases/find_cheapest_route.dart';
import 'features/trip_planner/domain/usecases/get_trip_data.dart';
import 'features/trip_planner/presentation/bloc/trip_planner_bloc.dart';
import 'features/trip_planner/presentation/bloc/trip_planner_event.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final dioClient = DioClient();
  final dataSource = TripRemoteDataSource(dioClient.dio);
  final repository = TripRepositoryImpl(dataSource);

  runApp(
    BlocProvider(
      create: (_) => TripPlannerBloc(
        getTripData: GetTripData(repository),
        findCheapestRoute: const FindCheapestRoute(),
      )..add(const LoadTripPlanner()),
      child: const TripPlannerApp(),
    ),
  );
}
