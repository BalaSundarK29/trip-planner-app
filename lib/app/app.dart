import 'package:material_ui/material_ui.dart';
import 'package:trip_planner/core/constants/app_strings.dart';

import '../features/trip_planner/presentation/screens/trip_planner_screen.dart';
import 'app_theme.dart';

class TripPlannerApp extends StatelessWidget {
  const TripPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const TripPlannerScreen(),
    );
  }
}
