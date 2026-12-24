import '../entities/city.dart';
import '../entities/connection.dart';
import '../repositories/trip_repository.dart';

class TripData {
  const TripData({required this.cities, required this.connections});

  final List<City> cities;
  final List<Connection> connections;
}

class GetTripData {
  const GetTripData(this._repository);

  final TripRepository _repository;

  Future<TripData> call() async {
    final results = await Future.wait([
      _repository.getCities(),
      _repository.getConnections(),
    ]);
    return TripData(
      cities: results[0] as List<City>,
      connections: results[1] as List<Connection>,
    );
  }
}
