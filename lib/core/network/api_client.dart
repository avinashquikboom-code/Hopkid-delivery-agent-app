import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import '../errors/failures.dart';

/// Centralized HTTP client for the Hopkid Delivery Partner App.
///
/// Features:
/// - Automatic Bearer token injection for authenticated endpoints.
/// - Single-flight refresh token rotation on HTTP 401 (prevents parallel refreshes).
/// - Automatic session clearing & login redirect when refresh fails.
/// - Separate handling for HTTP 401 (AuthFailure) vs 403 (ForbiddenFailure).
/// - Structured debug logging without ever printing raw tokens.
class ApiClient {
  final Dio _dio;
  final Dio _refreshDio;
  final FlutterSecureStorage _secureStorage;
  final FutureOr<void> Function()? onSessionExpired;

  Completer<String?>? _refreshCompleter;
  bool _handlingExpiration = false;

  static const _publicAuthPaths = <String>[
    '/auth/send-otp',
    '/auth/verify-otp',
    '/auth/login',
    '/auth/refresh',
  ];

  ApiClient({
    Dio? dio,
    FlutterSecureStorage? secureStorage,
    this.onSessionExpired,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _refreshDio = Dio(
         BaseOptions(
           baseUrl: AppConstants.apiBaseUrl,
           connectTimeout: AppConstants.apiTimeout,
           receiveTimeout: AppConstants.apiTimeout,
           headers: {'Content-Type': 'application/json'},
         ),
       ),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: AppConstants.apiBaseUrl,
               connectTimeout: AppConstants.apiTimeout,
               receiveTimeout: AppConstants.apiTimeout,
               headers: {'Content-Type': 'application/json'},
             ),
           ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isPublic = _isPublicAuthPath(options.path);
          if (!isPublic) {
            final token = await _secureStorage.read(
              key: AppConstants.tokenStorageKey,
            );
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            _log(
              'REQ ${options.method} ${options.path} | auth=${token != null && token.isNotEmpty}',
            );
          } else {
            _log('REQ ${options.method} ${options.path} | public');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          _log(
            'RES ${response.requestOptions.method} ${response.requestOptions.path} | status=${response.statusCode}',
          );
          handler.next(response);
        },
        onError: (err, handler) async {
          final status = err.response?.statusCode;
          final path = err.requestOptions.path;
          final method = err.requestOptions.method;
          final alreadyRetried = err.requestOptions.extra['__retried'] == true;
          final isPublic = _isPublicAuthPath(path);

          _log(
            'ERR $method $path | status=$status | type=${err.type.name} | retried=$alreadyRetried',
          );

          if (status == 401 && !isPublic && !alreadyRetried) {
            _log('AUTH 401 on $path | attempting single-flight token refresh');
            final newToken = await _refreshAccessToken();
            if (newToken != null && newToken.isNotEmpty) {
              _log('AUTH refresh succeeded | retrying $method $path');
              final retryOptions = err.requestOptions;
              retryOptions.extra['__retried'] = true;
              retryOptions.headers['Authorization'] = 'Bearer $newToken';
              try {
                final retryResponse = await _dio.fetch<dynamic>(retryOptions);
                return handler.resolve(retryResponse);
              } on DioException catch (retryErr) {
                return handler.next(retryErr);
              }
            } else {
              _log('AUTH refresh failed | clearing session and redirecting');
              await _handleSessionExpired();
            }
          }

          handler.next(err);
        },
      ),
    );
  }

  bool get isConfigured => AppConstants.apiBaseUrl.isNotEmpty;

  bool _isPublicAuthPath(String path) =>
      _publicAuthPaths.any((segment) => path.contains(segment));

  void _log(String message) {
    if (kDebugMode) {
      debugPrint('[HopkidAPI] $message');
    }
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }
    _refreshCompleter = Completer<String?>();
    try {
      final refreshToken = await _secureStorage.read(
        key: AppConstants.refreshTokenKey,
      );
      if (refreshToken == null || refreshToken.isEmpty) {
        _log('AUTH no refresh token available in secure storage');
        _refreshCompleter!.complete(null);
        return null;
      }

      final res = await _refreshDio.post<Map<String, dynamic>>(
        '/partner/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final newAccess = res.data?['accessToken']?.toString();
      final newRefresh = res.data?['refreshToken']?.toString();
      if (newAccess == null || newAccess.isEmpty) {
        _log('AUTH refresh response missing accessToken');
        _refreshCompleter!.complete(null);
        return null;
      }

      await _secureStorage.write(
        key: AppConstants.tokenStorageKey,
        value: newAccess,
      );
      if (newRefresh != null && newRefresh.isNotEmpty) {
        await _secureStorage.write(
          key: AppConstants.refreshTokenKey,
          value: newRefresh,
        );
      }
      _handlingExpiration = false;
      _refreshCompleter!.complete(newAccess);
      return newAccess;
    } catch (e) {
      _log('AUTH refresh request threw error: ${e.runtimeType}');
      _refreshCompleter!.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _handleSessionExpired() async {
    if (_handlingExpiration) return;
    _handlingExpiration = true;
    await _secureStorage.delete(key: AppConstants.tokenStorageKey);
    await _secureStorage.delete(key: AppConstants.refreshTokenKey);
    if (onSessionExpired != null) {
      await onSessionExpired!();
    }
    Future.delayed(const Duration(milliseconds: 500), () {
      _handlingExpiration = false;
    });
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> put<T>(String path, {Object? data}) async {
    try {
      return await _dio.put<T>(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> patch<T>(String path, {Object? data}) async {
    try {
      return await _dio.patch<T>(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Failure _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const NetworkFailure();
    }
    final status = e.response?.statusCode;
    final body = e.response?.data;
    final serverMessage = body is Map
        ? (body['message'] ?? body['error'])?.toString()
        : null;

    if (status == 401) {
      return AuthFailure(
        serverMessage?.isNotEmpty == true
            ? serverMessage!
            : 'Session expired. Please sign in again.',
      );
    }
    if (status == 403) {
      return ForbiddenFailure(
        serverMessage?.isNotEmpty == true
            ? serverMessage!
            : 'You do not have permission to access this resource.',
      );
    }
    return ServerFailure(
      serverMessage?.isNotEmpty == true
          ? serverMessage!
          : (e.response?.statusMessage ?? 'Request failed. Please try again.'),
      statusCode: status,
    );
  }
}
