import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/trip_route.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/route_result/route_result_component.dart';

import '../../../../../core/constants/app_strings.dart';
import 'route_map.dart';

class RouteResultCard extends StatefulWidget {
  const RouteResultCard({required this.routes, super.key});

  final List<TripRoute> routes;

  @override
  State<RouteResultCard> createState() => _RouteResultCardState();
}

class _RouteResultCardState extends State<RouteResultCard> {
  late List<TripRoute> _sortedRoutes;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _sortRoutes();
  }

  @override
  void didUpdateWidget(covariant RouteResultCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.routes, widget.routes)) {
      _selectedIndex = 0;
      _sortRoutes();
    }
  }

  void _sortRoutes() {
    _sortedRoutes = List<TripRoute>.of(widget.routes)
      ..sort((a, b) {
        final priceComparison = a.totalPrice.compareTo(b.totalPrice);

        if (priceComparison != 0) {
          return priceComparison;
        }

        return a.legs.length.compareTo(b.legs.length);
      });
  }

  String _formatPrice(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  void _selectRoute(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sortedRoutes.isEmpty) {
      return const SizedBox.shrink();
    }

    final safeIndex = _selectedIndex.clamp(0, _sortedRoutes.length - 1).toInt();

    final selectedRoute = _sortedRoutes[safeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.routesAvailable(_sortedRoutes.length),
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 12),

        // Responsive horizontal route selection.
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = math.min(constraints.maxWidth * 0.82, 300.0);

            final cardHeight = cardWidth / 1.75;

            return SizedBox(
              height: cardHeight + 8,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _sortedRoutes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: cardWidth,
                    height: cardHeight,
                    child: RouteSelectionCard(
                      route: _sortedRoutes[index],
                      index: index,
                      selected: index == safeIndex,
                      formatPrice: _formatPrice,
                      onTap: () => _selectRoute(index),
                    ),
                  );
                },
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Selected journey details.
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.journeyDetails,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                AppStrings.routePosition(safeIndex + 1, _sortedRoutes.length),
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        TotalPriceCard(
          totalPrice: selectedRoute.totalPrice,
          formatPrice: _formatPrice,
        ),

        const SizedBox(height: 8),

        if (selectedRoute.legs.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.check_circle_outline, color: Colors.green),
              title: Text(AppStrings.alreadyAtDestination),
              subtitle: Text(AppStrings.noFlightRequired),
            ),
          )
        else
          ...selectedRoute.legs.asMap().entries.map(
            (entry) => JourneyLegTile(
              index: entry.key,
              leg: entry.value,
              formatPrice: _formatPrice,
            ),
          ),

        const SizedBox(height: 16),

        Text(
          AppStrings.routeMap,
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 8),

        RouteMap(key: ValueKey(selectedRoute), route: selectedRoute),

        const SizedBox(height: 4),

        const Text(
          AppStrings.mapAttribution,
          style: TextStyle(fontSize: 11, color: Colors.black54),
        ),
      ],
    );
  }
}
