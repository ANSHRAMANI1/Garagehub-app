import 'dart:io';
import 'package:dio/dio.dart';

// ─────────────────────────────────────────────
// EXCEPTIONS
// ─────────────────────────────────────────────

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}

// ─────────────────────────────────────────────
// TOKEN STORAGE (implement with your storage solution)
// ─────────────────────────────────────────────

abstract class TokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens({required String access, required String refresh});
  Future<void> clearTokens();
}

// ─────────────────────────────────────────────
// API RESPONSE WRAPPER
// ─────────────────────────────────────────────

class ApiResponse<T> {
  final T? data;
  final String? message;
  final int statusCode;
  final bool success;

  const ApiResponse({
    this.data,
    this.message,
    required this.statusCode,
    required this.success,
  });
}

// ─────────────────────────────────────────────
// API CLIENT
// ─────────────────────────────────────────────

class ApiClient {
  static ApiClient? _instance;
  late final Dio _dio;
  late final Dio _refreshDio; // Separate Dio instance for token refresh
  final TokenStorage? tokenStorage;

  // ── Config ──────────────────────────────────
  static const String baseUrl = 'https://api.example.com'; // TODO: update
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ── Singleton ────────────────────────────────
  ApiClient._({this.tokenStorage}) {
    _dio = _buildDio();
    _refreshDio = _buildDio(); // no interceptors — used only for refresh calls
    _attachInterceptors();
  }

  factory ApiClient({TokenStorage? tokenStorage}) {
    _instance ??= ApiClient._(tokenStorage: tokenStorage);
    return _instance!;
  }

  static ApiClient get instance {
    assert(_instance != null, 'ApiClient must be initialised first.');
    return _instance!;
  }

  // ── Dio builder ──────────────────────────────
  Dio _buildDio() => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      sendTimeout: sendTimeout,
      headers: {
        HttpHeaders.contentTypeHeader: 'application/json',
        HttpHeaders.acceptHeader: 'application/json',
      },
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  // ── Interceptors ─────────────────────────────
  void _attachInterceptors() {
    _dio.interceptors.addAll([
      _AuthInterceptor(tokenStorage: tokenStorage, refreshDio: _refreshDio),
      _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);
  }

  // ── Public helpers ───────────────────────────

  /// Update the base URL at runtime (e.g. env switching).
  void setBaseUrl(String url) {
    _dio.options.baseUrl = url;
  }

  /// Inject a custom header for all subsequent requests (e.g. Accept-Language).
  void setHeader(String key, String value) {
    _dio.options.headers[key] = value;
  }

  void removeHeader(String key) {
    _dio.options.headers.remove(key);
  }

  // ── HTTP Methods ─────────────────────────────

  Future<ApiResponse<T>> get<T>(
      String path, {
        Map<String, dynamic>? queryParameters,
        Options? options,
        T Function(dynamic)? fromJson,
      }) async {
    final response = await _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
    return _wrap<T>(response, fromJson);
  }

  Future<ApiResponse<T>> post<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        T Function(dynamic)? fromJson,
      }) async {
    final response = await _dio.post<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return _wrap<T>(response, fromJson);
  }

  Future<ApiResponse<T>> put<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        T Function(dynamic)? fromJson,
      }) async {
    final response = await _dio.put<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return _wrap<T>(response, fromJson);
  }

  Future<ApiResponse<T>> patch<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        T Function(dynamic)? fromJson,
      }) async {
    final response = await _dio.patch<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return _wrap<T>(response, fromJson);
  }

  Future<ApiResponse<T>> delete<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        T Function(dynamic)? fromJson,
      }) async {
    final response = await _dio.delete<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return _wrap<T>(response, fromJson);
  }

  /// Multipart file upload helper.
  Future<ApiResponse<T>> upload<T>(
      String path, {
        required FormData formData,
        ProgressCallback? onSendProgress,
        Options? options,
        T Function(dynamic)? fromJson,
      }) async {
    final response = await _dio.post<dynamic>(
      path,
      data: formData,
      onSendProgress: onSendProgress,
      options: options ??
          Options(headers: {
            HttpHeaders.contentTypeHeader: 'multipart/form-data',
          }),
    );
    return _wrap<T>(response, fromJson);
  }

  /// File download helper.
  Future<void> download(
      String url,
      String savePath, {
        ProgressCallback? onReceiveProgress,
        Options? options,
      }) async {
    await _dio.download(
      url,
      savePath,
      onReceiveProgress: onReceiveProgress,
      options: options,
    );
  }

  // ── Internal ─────────────────────────────────

  ApiResponse<T> _wrap<T>(Response response, T Function(dynamic)? fromJson) {
    final isSuccess = response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300;

    return ApiResponse<T>(
      data: fromJson != null && response.data != null
          ? fromJson(response.data)
          : response.data as T?,
      message: _extractMessage(response.data),
      statusCode: response.statusCode ?? 0,
      success: isSuccess,
    );
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message']?.toString() ??
          data['msg']?.toString() ??
          data['error']?.toString();
    }
    return null;
  }
}

// ─────────────────────────────────────────────
// AUTH INTERCEPTOR  (Bearer + auto-refresh)
// ────────────5─────────────────────────────────

class _AuthInterceptor extends Interceptor {
  final TokenStorage? tokenStorage;
  final Dio refreshDio;
  bool _isRefreshing = false;
  final List<_RetryRequest> _pendingQueue = [];

  _AuthInterceptor({required this.tokenStorage, required this.refreshDio});

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    final token = await tokenStorage?.getAccessToken();
    if (token != null) {
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      // Queue the request until token refresh completes
      final completer = _RetryRequest(err, handler);
      _pendingQueue.add(completer);
      return;
    }

    _isRefreshing = true;
    try {
      final newToken = await _refresh();
      if (newToken == null) throw Exception('Refresh failed');

      // Retry original request with new token
      final opts = err.requestOptions
        ..headers[HttpHeaders.authorizationHeader] = 'Bearer $newToken';
      final retryResponse = await refreshDio.fetch(opts);
      handler.resolve(retryResponse);

      // Drain queue
      for (final r in _pendingQueue) {
        final retryOpts = r.error.requestOptions
          ..headers[HttpHeaders.authorizationHeader] = 'Bearer $newToken';
        final retryRes = await refreshDio.fetch(retryOpts);
        r.handler.resolve(retryRes);
      }
    } catch (_) {
      await tokenStorage?.clearTokens();
      for (final r in _pendingQueue) {
        r.handler.next(r.error);
      }
      handler.next(err);
    } finally {
      _pendingQueue.clear();
      _isRefreshing = false;
    }
  }

  Future<String?> _refresh() async {
    final refreshToken = await tokenStorage?.getRefreshToken();
    if (refreshToken == null) return null;

    final response = await refreshDio.post<dynamic>(
      '/auth/refresh', // TODO: update to your refresh endpoint
      data: {'refresh_token': refreshToken},
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final access = data['access_token'] as String?;
      final refresh = data['refresh_token'] as String?;
      if (access != null && refresh != null) {
        await tokenStorage?.saveTokens(access: access, refresh: refresh);
        return access;
      }
    }
    return null;
  }
}

class _RetryRequest {
  final DioException error;
  final ErrorInterceptorHandler handler;
  _RetryRequest(this.error, this.handler);
}

// ─────────────────────────────────────────────
// LOGGING INTERCEPTOR
// ─────────────────────────────────────────────

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // ignore: avoid_print
    print('← ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // ignore: avoid_print
    print('✗ ${err.response?.statusCode} ${err.requestOptions.uri}: ${err.message}');
    handler.next(err);
  }
}

// ─────────────────────────────────────────────
// ERROR INTERCEPTOR
// ─────────────────────────────────────────────

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final apiException = switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
          ApiException(
            message: 'Request timed out. Please check your connection.',
            statusCode: null,
          ),
      DioExceptionType.connectionError => ApiException(
        message: 'No internet connection.',
        statusCode: null,
      ),
      DioExceptionType.badResponse => ApiException(
        message: _extractServerMessage(err.response?.data) ??
            'Server error (${err.response?.statusCode})',
        statusCode: err.response?.statusCode,
        data: err.response?.data,
      ),
      DioExceptionType.cancel => ApiException(
        message: 'Request was cancelled.',
        statusCode: null,
      ),
      _ => ApiException(
        message: err.message ?? 'An unexpected error occurred.',
        statusCode: err.response?.statusCode,
      ),
    };

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: apiException,
        response: err.response,
        type: err.type,
      ),
    );
  }

  String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message']?.toString() ??
          data['error']?.toString() ??
          data['msg']?.toString();
    }
    return null;
  }
}