import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';

class ApiClient {
  final Dio dio;
  final FlutterSecureStorage _secureStorage;
  String? _accessToken;
  void Function()? onSessionExpired;

  ApiClient._({
    required this.dio,
    required FlutterSecureStorage secureStorage,
  }) : _secureStorage = secureStorage {
    dio.options = BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    );

    dio.interceptors.add(_AuthInterceptor(this));
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  static ApiClient? _instance;

  static ApiClient get instance {
    _instance ??= ApiClient._(
      dio: Dio(),
      secureStorage: const FlutterSecureStorage(),
    );
    return _instance!;
  }

  String? get accessToken => _accessToken;

  Future<void> setTokens({
    required String accessToken,
    required String refreshToken,
    required String userId,
  }) async {
    _accessToken = accessToken;
    await _secureStorage.write(key: AppConfig.accessTokenKey, value: accessToken);
    await _secureStorage.write(key: AppConfig.refreshTokenKey, value: refreshToken);
    await _secureStorage.write(key: AppConfig.userIdKey, value: userId);
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    await _secureStorage.deleteAll();
  }

  Future<String?> getStoredAccessToken() async {
    _accessToken ??= await _secureStorage.read(key: AppConfig.accessTokenKey);
    return _accessToken;
  }

  Future<String?> getStoredRefreshToken() async {
    return _secureStorage.read(key: AppConfig.refreshTokenKey);
  }

  Future<String?> getStoredUserId() async {
    return _secureStorage.read(key: AppConfig.userIdKey);
  }

  Future<bool> hasValidSession() async {
    final token = await getStoredAccessToken();
    final userId = await getStoredUserId();
    return token != null && userId != null;
  }
}

class _AuthInterceptor extends Interceptor {
  final ApiClient _client;

  _AuthInterceptor(this._client);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _client.getStoredAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _client.clearTokens();
      _client.onSessionExpired?.call();
      handler.resolve(Response(
        requestOptions: err.requestOptions,
        statusCode: 401,
        data: {'message': 'Sesi anda sudah habis, silahkan login ulang'},
      ));
      return;
    }
    handler.next(err);
  }
}
