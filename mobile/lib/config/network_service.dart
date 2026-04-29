import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/helpers/auth_storage.dart';

class NetworkService {
  NetworkService._internal();
  static final NetworkService instance = NetworkService._internal();

  late final Dio dio = _build();

  Dio _build() {
    final d = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ));

    d.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = AuthStorage.token;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (err, handler) {
        if (err.response?.statusCode == 401) {
          AuthStorage.clear();
        }
        handler.next(err);
      },
    ));

    return d;
  }
}
