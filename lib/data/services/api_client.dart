import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// HTTP client prepared for future integration with the Sumeya Hotel Node.js / Express REST API.
class ApiClient {
  final Dio dio;

  ApiClient({String baseUrl = 'https://api.sumeyahotel.example/api'})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
