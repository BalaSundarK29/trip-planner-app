import 'package:flutter_test/flutter_test.dart';

import 'package:trip_planner/features/trip_planner/domain/entities/connection.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/geo_point.dart';
import 'package:trip_planner/features/trip_planner/domain/usecases/find_cheapest_route.dart';

class FakeGeoPoint extends Fake implements GeoPoint {}

void main() {
  late FindCheapestRoute findCheapestRoute;

  final coordinates = FakeGeoPoint();

  Connection connection(String from, String to, double price) {
    return Connection(
      from: from,
      to: to,
      price: price,
      fromCoordinates: coordinates,
      toCoordinates: coordinates,
    );
  }

  setUp(() {
    findCheapestRoute = const FindCheapestRoute();
  });

  group('FindCheapestRoute', () {
    test('returns direct route when direct connection exists', () {
      final connections = [
        connection('London', 'Tokyo', 220),
        connection('London', 'Porto', 50),
        connection('Porto', 'Tokyo', 200),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Tokyo',
      );

      expect(result, hasLength(1));
      expect(result.first.totalPrice, 220);
      expect(result.first.legs, hasLength(1));
      expect(result.first.cities, ['London', 'Tokyo']);
    });

    test('finds cheapest indirect route', () {
      final connections = [
        connection('London', 'Tokyo', 500),
        connection('London', 'Porto', 50),
        connection('Porto', 'Madrid', 40),
        connection('Madrid', 'Tokyo', 50),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Tokyo',
      );

      expect(result.first.totalPrice, 140);
      expect(result.first.legs, hasLength(3));
      expect(result.first.cities, ['London', 'Porto', 'Madrid', 'Tokyo']);
    });

    test('chooses cheapest route when direct and indirect exist', () {
      final connections = [
        connection('London', 'Cape Town', 900),
        connection('London', 'Porto', 50),
        connection('Porto', 'Madrid', 40),
        connection('Madrid', 'Cape Town', 50),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Cape Town',
      );

      expect(result.first.totalPrice, 140);
      expect(result.first.legs, hasLength(3));
    });

    test('prefers direct route when total prices are equal', () {
      final connections = [
        connection('London', 'Tokyo', 100),
        connection('London', 'Porto', 40),
        connection('Porto', 'Tokyo', 60),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Tokyo',
      );

      expect(result.first.totalPrice, 100);
      expect(result.first.legs, hasLength(1));
      expect(result.first.cities, ['London', 'Tokyo']);
    });

    test('returns empty list when no route exists', () {
      final connections = [
        connection('London', 'Tokyo', 220),
        connection('Sydney', 'Perth', 100),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Perth',
      );

      expect(result, isEmpty);
    });

    test('returns zero price when departure and destination are same', () {
      final result = findCheapestRoute(
        connections: [],
        departure: 'London',
        destination: 'London',
      );

      expect(result, hasLength(1));
      expect(result.first.totalPrice, 0);
      expect(result.first.legs, isEmpty);
    });

    test('selects cheaper duplicate connection', () {
      final connections = [
        connection('London', 'Porto', 70),
        connection('London', 'Porto', 50),
        connection('Porto', 'Tokyo', 100),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Tokyo',
      );

      expect(result.first.totalPrice, 150);
      expect(result.first.legs.first.price, 50);
    });

    test('supports zero-price connections', () {
      final connections = [
        connection('London', 'Dubai', 0),
        connection('Dubai', 'Tokyo', 100),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Tokyo',
      );

      expect(result.first.totalPrice, 100);
      expect(result.first.legs, hasLength(2));
    });

    test('handles cycles without getting stuck', () {
      final connections = [
        connection('London', 'Tokyo', 100),
        connection('Tokyo', 'London', 20),
        connection('London', 'Porto', 30),
        connection('Porto', 'Tokyo', 40),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Tokyo',
      );

      expect(result.first.totalPrice, 70);
      expect(result.first.cities, ['London', 'Porto', 'Tokyo']);
    });

    test('respects directed connections', () {
      final connections = [connection('Perth', 'Tokyo', 350)];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'Tokyo',
        destination: 'Perth',
      );

      expect(result, isEmpty);
    });

    test('calculates decimal prices correctly', () {
      final connections = [
        connection('London', 'Lisbon', 10.50),
        connection('Lisbon', 'Sydney', 20.25),
      ];

      final result = findCheapestRoute(
        connections: connections,
        departure: 'London',
        destination: 'Sydney',
      );

      expect(result.first.totalPrice, closeTo(30.75, 0.000001));
    });

    test('rejects negative connection prices', () {
      final connections = [connection('London', 'Tokyo', -10)];

      expect(
        () => findCheapestRoute(
          connections: connections,
          departure: 'London',
          destination: 'Tokyo',
        ),
        throwsArgumentError,
      );
    });

    test('rejects infinite connection prices', () {
      final connections = [connection('London', 'Tokyo', double.infinity)];

      expect(
        () => findCheapestRoute(
          connections: connections,
          departure: 'London',
          destination: 'Tokyo',
        ),
        throwsArgumentError,
      );
    });

    test('rejects NaN connection prices', () {
      final connections = [connection('London', 'Tokyo', double.nan)];

      expect(
        () => findCheapestRoute(
          connections: connections,
          departure: 'London',
          destination: 'Tokyo',
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty departure city', () {
      expect(
        () => findCheapestRoute(
          connections: [],
          departure: '',
          destination: 'Tokyo',
        ),
        throwsArgumentError,
      );
    });
  });
}
