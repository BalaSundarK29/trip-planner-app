import 'package:dio/dio.dart';

import '../config/app_config.dart';

class DioClient {
  DioClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            sendTimeout: const Duration(seconds: 15),
            responseType: ResponseType.json,
            headers: const {'Accept': 'application/json'},
          ),
        );

  final Dio dio;
}
