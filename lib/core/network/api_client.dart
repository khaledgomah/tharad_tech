import 'package:dio/dio.dart';

class ApiClient {
  ApiClient({
    required String baseUrl,
    Dio? dio,
  }) : _dio =
            dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                headers: <String, String>{
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Future<Response<Map<String, dynamic>>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    String? token,
  }) async {
    return _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: queryParameters,
      options: _options(token),
    );
  }

  Future<Response<Map<String, dynamic>>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    String? token,
  }) async {
    return _dio.post<Map<String, dynamic>>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: _options(token),
    );
  }

  Future<Response<Map<String, dynamic>>> delete(
    String path, {
    Object? data,
    String? token,
  }) async {
    return _dio.delete<Map<String, dynamic>>(
      path,
      data: data,
      options: _options(token),
    );
  }

  Options _options(String? token) {
    final Map<String, String> headers = <String, String>{};

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return Options(headers: headers);
  }
}
