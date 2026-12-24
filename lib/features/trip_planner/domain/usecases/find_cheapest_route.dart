import 'package:collection/collection.dart';

import '../../../../core/constants/app_strings.dart';
import '../entities/connection.dart';
import '../entities/trip_route.dart';

/// Finds the cheapest route using Dijkstra's algorithm.
///
/// Connections are directed edges and prices are non-negative weights.
///
/// Tie-breaking:
/// 1. Lowest total price.
/// 2. Fewest number of legs.
///
/// Returns a one-element list for a successful route,
/// or an empty list when no route exists.
///
/// Time complexity: O((V + E) log E) with a lazy priority queue.
/// Space complexity: O(V + E).
class FindCheapestRoute {
  const FindCheapestRoute();

  List<TripRoute> call({
    required List<Connection> connections,
    required String departure,
    required String destination,
  }) {
    final start = departure.trim();
    final target = destination.trim();

    if (start.isEmpty || target.isEmpty) {
      throw ArgumentError(AppStrings.missingRouteCities);
    }

    if (start == target) {
      return const [TripRoute(legs: [], totalPrice: 0)];
    }

    // Build adjacency list and validate every connection.
    final adjacency = <String, List<Connection>>{};

    for (final connection in connections) {
      final price = connection.price;

      if (!price.isFinite || price < 0) {
        throw ArgumentError(AppStrings.invalidRoutePrices);
      }

      adjacency.putIfAbsent(connection.from, () => []).add(connection);
    }

    // Best known price and leg count for each city.
    final distances = <String, double>{start: 0};
    final legCounts = <String, int>{start: 0};

    // Previous edge used to reach each city.
    final previous = <String, Connection>{};

    // Min-priority queue: cheapest price, then fewest legs.
    final queue = PriorityQueue<_QueueEntry>((a, b) {
      final priceComparison = a.totalPrice.compareTo(b.totalPrice);

      if (priceComparison != 0) {
        return priceComparison;
      }

      return a.legCount.compareTo(b.legCount);
    });

    queue.add(_QueueEntry(city: start, totalPrice: 0, legCount: 0));

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();

      // Ignore stale queue entries.
      if (current.totalPrice != distances[current.city] ||
          current.legCount != legCounts[current.city]) {
        continue;
      }

      // The cheapest destination has been reached.
      if (current.city == target) {
        break;
      }

      final outgoingConnections =
          adjacency[current.city] ?? const <Connection>[];

      for (final connection in outgoingConnections) {
        final nextCity = connection.to;
        final newPrice = current.totalPrice + connection.price;

        if (!newPrice.isFinite) {
          throw ArgumentError(AppStrings.invalidRoutePrices);
        }

        final newLegCount = current.legCount + 1;

        final oldPrice = distances[nextCity];
        final oldLegCount = legCounts[nextCity];

        final isBetter =
            oldPrice == null ||
            newPrice < oldPrice ||
            (newPrice == oldPrice &&
                (oldLegCount == null || newLegCount < oldLegCount));

        if (!isBetter) continue;

        distances[nextCity] = newPrice;
        legCounts[nextCity] = newLegCount;
        previous[nextCity] = connection;

        queue.add(
          _QueueEntry(
            city: nextCity,
            totalPrice: newPrice,
            legCount: newLegCount,
          ),
        );
      }
    }

    final cheapestPrice = distances[target];

    if (cheapestPrice == null) {
      return const [];
    }

    // Reconstruct the route from destination to departure.
    final routeLegs = <Connection>[];
    var currentCity = target;

    while (currentCity != start) {
      final connection = previous[currentCity];

      if (connection == null) {
        return const [];
      }

      routeLegs.add(connection);
      currentCity = connection.from;
    }

    final orderedLegs = routeLegs.reversed.toList(growable: false);

    return [
      TripRoute(
        legs: List<Connection>.unmodifiable(orderedLegs),
        totalPrice: cheapestPrice,
      ),
    ];
  }
}

class _QueueEntry {
  const _QueueEntry({
    required this.city,
    required this.totalPrice,
    required this.legCount,
  });

  final String city;
  final double totalPrice;
  final int legCount;
}
