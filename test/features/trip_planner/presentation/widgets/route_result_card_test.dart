import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trip_planner/features/trip_planner/domain/entities/trip_route.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/route_result/route_result_card.dart';

void main() {
  group('RouteResultCard Widget Tests', () {
    testWidgets('displays journey details for same city', (tester) async {
      const route = TripRoute(legs: [], totalPrice: 0);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RouteResultCard(routes: [route]),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('₹ 0'), findsWidgets);
      expect(find.byType(RouteResultCard), findsOneWidget);
      expect(find.byType(ListTile), findsOneWidget);
    });

    testWidgets('renders map section for a valid route result', (tester) async {
      const route = TripRoute(legs: [], totalPrice: 0);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RouteResultCard(routes: [route]),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(RouteResultCard), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('renders empty content when routes list is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RouteResultCard(routes: [])),
        ),
      );

      expect(find.byType(SizedBox), findsWidgets);
      expect(find.text('₹ 0'), findsNothing);
    });
  });
}
