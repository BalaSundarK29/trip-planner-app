import '../entities/city.dart';
import '../entities/connection.dart';

abstract interface class TripRepository {
  Future<List<City>> getCities();
  Future<List<Connection>> getConnections();
}
