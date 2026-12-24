import '../../domain/entities/city.dart';
import '../../domain/entities/connection.dart';
import '../../domain/repositories/trip_repository.dart';
import '../datasources/trip_remote_data_source.dart';

class TripRepositoryImpl implements TripRepository {
  const TripRepositoryImpl(this._remoteDataSource);

  final TripRemoteDataSource _remoteDataSource;

  @override
  Future<List<City>> getCities() => _remoteDataSource.getCities();

  @override
  Future<List<Connection>> getConnections() => _remoteDataSource.getConnections();
}
