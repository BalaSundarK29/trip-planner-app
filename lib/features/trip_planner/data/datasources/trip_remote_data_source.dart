import 'package:dio/dio.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/city_model.dart';
import '../models/connection_model.dart';

class TripRemoteDataSource {
  const TripRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<ConnectionModel>> getConnections() {
    return _getItems<ConnectionModel>(
      endpoint: '/connections',
      responseKey: 'connections',
      invalidArrayMessage: AppStrings.invalidConnectionsArray,
      invalidItemMessage: AppStrings.invalidConnectionItem,
      parser: ConnectionModel.fromJson,
    );
  }

  Future<List<CityModel>> getCities() {
    return _getItems<CityModel>(
      endpoint: '/cities',
      responseKey: 'cities',
      invalidArrayMessage: AppStrings.invalidCitiesArray,
      invalidItemMessage: AppStrings.invalidCityItem,
      parser: CityModel.fromJson,
    );
  }

  Future<List<T>> _getItems<T>({
    required String endpoint,
    required String responseKey,
    required String invalidArrayMessage,
    required String invalidItemMessage,
    required T Function(Map<String, dynamic>) parser,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(endpoint);
      final rawItems = response.data?[responseKey];

      if (rawItems is! List) {
        throw FormatException(invalidArrayMessage);
      }

      return rawItems
          .map<T>((item) {
            if (item is! Map) {
              throw FormatException(invalidItemMessage);
            }

            return parser(Map<String, dynamic>.from(item));
          })
          .toList(growable: false);
    } on DioException catch (error) {
      throw AppException(_networkMessage(error), cause: error);
    } on FormatException catch (error) {
      throw AppException(
        AppStrings.invalidResponse(responseKey, error.message),
        cause: error,
      );
    } on TypeError catch (error) {
      throw AppException(
        AppStrings.invalidResponse(responseKey, 'Invalid JSON field types'),
        cause: error,
      );
    }
  }

  String _networkMessage(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return AppStrings.networkTimeout;
    }

    if (error.type == DioExceptionType.connectionError) {
      return AppStrings.connectionFailed;
    }

    final statusCode = error.response?.statusCode;

    return statusCode == null
        ? AppStrings.networkError
        : AppStrings.routePriceHttpError(statusCode);
  }
}
