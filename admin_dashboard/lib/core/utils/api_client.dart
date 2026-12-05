import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminApiClient {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://campuscore-bfrq.onrender.com/api/v1',
  );
  late final Dio _dio;

  /// Called when a request comes back 401 (expired/invalid token) after the
  /// stored token has been cleared. The router wires this to the auth
  /// notifier so the app redirects to the login screen instead of leaving
  /// every screen stuck in a failed, blank state.
  void Function()? onSessionExpired;

  AdminApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('admin_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        final isAuthPath =
            error.requestOptions.path.contains('/auth/');
        if (error.response?.statusCode == 401 && !isAuthPath) {
          // Token expired — clear it and notify the app so the router
          // redirects to login instead of leaving a blank screen.
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('admin_token');
          onSessionExpired?.call();
        }
        return handler.next(error);
      },
    ));
  }

  Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);

  Future<Response> delete(String path) =>
      _dio.delete(path);
}

final adminApi = AdminApiClient();
