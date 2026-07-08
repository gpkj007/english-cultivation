import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

const _tokenKey = 'auth_token';
const _phoneKey = 'saved_phone';
const _passwordKey = 'saved_password';

String get _baseUrl {
  if (kIsWeb) return 'http://localhost:8080/api/v1';
  if (Platform.isAndroid) return 'http://10.0.2.2:8080/api/v1';
  return 'http://localhost:8080/api/v1';
}

Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final prefs = await _prefs;
    final token = prefs.getString(_tokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      SharedPreferences.getInstance().then((p) => p.remove(_tokenKey));
    }
    handler.next(err);
  }
}

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(AuthInterceptor());
  }

  Future<String?> getToken() async {
    final prefs = await _prefs;
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
  }

  Future<String?> getSavedPhone() async {
    final prefs = await _prefs;
    return prefs.getString(_phoneKey);
  }

  Future<void> saveCredentials(String phone, String password) async {
    final prefs = await _prefs;
    await prefs.setString(_phoneKey, phone);
    await prefs.setString(_passwordKey, password);
  }

  Future<Map<String, String>?> getSavedCredentials() async {
    final prefs = await _prefs;
    final phone = prefs.getString(_phoneKey);
    final password = prefs.getString(_passwordKey);
    if (phone == null || password == null) return null;
    return {'phone': phone, 'password': password};
  }

  Future<void> clearCredentials() async {
    final prefs = await _prefs;
    await prefs.remove(_phoneKey);
    await prefs.remove(_passwordKey);
  }

  Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);

  Future<Response> delete(String path) => _dio.delete(path);
}

final apiClient = ApiClient();
