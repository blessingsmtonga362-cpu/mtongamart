import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../storage/secure_storage_service.dart';
import 'api_exceptions.dart';

class ApiClient {
  static final ApiClient _shared = ApiClient._internal();

  final http.Client _client;
  final SecureStorageService _storageService;
  final String _baseUrl;

  // All default API services share one client and one in-flight token refresh.
  Future<bool>? _refreshFuture;

  factory ApiClient({
    http.Client? client,
    SecureStorageService? storageService,
    String? baseUrl,
  }) {
    if (client == null && storageService == null && baseUrl == null) {
      return _shared;
    }
    return ApiClient._internal(
      client: client,
      storageService: storageService,
      baseUrl: baseUrl,
    );
  }

  ApiClient._internal({
    http.Client? client,
    SecureStorageService? storageService,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _storageService = storageService ?? SecureStorageService(),
        _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceFirst(RegExp(r'/+$'), '');

  String get baseUrl => _baseUrl;

  Future<Map<String, String>> _buildHeaders({
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = await _storageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }

    return headers;
  }

  Uri _parseUri(String path, [Map<String, String>? queryParams]) {
    final fullUrl = path.startsWith('http') ? path : '$_baseUrl$path';
    final uri = Uri.parse(fullUrl);
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParams,
    bool requiresAuth = true,
    Map<String, String>? headers,
    bool isRetry = false,
  }) async {
    return _sendRequest(
      () async {
        final requestHeaders = await _buildHeaders(
          requiresAuth: requiresAuth,
          extraHeaders: headers,
        );
        final uri = _parseUri(path, queryParams);
        return await _client
            .get(uri, headers: requestHeaders)
            .timeout(ApiConfig.timeout);
      },
      requiresAuth: requiresAuth,
      retryFn: isRetry
          ? null
          : () => get(
                path,
                queryParams: queryParams,
                requiresAuth: requiresAuth,
                headers: headers,
                isRetry: true,
              ),
    );
  }

  Future<http.Response> getBytes(
    String path, {
    bool requiresAuth = true,
  }) async {
    Future<http.Response> send() async {
      final headers = await _buildHeaders(requiresAuth: requiresAuth);
      headers.remove('Content-Type');
      return _client
          .get(_parseUri(path), headers: headers)
          .timeout(ApiConfig.timeout);
    }

    var response = await send();
    if (response.statusCode == 401 && requiresAuth) {
      if (await _handleTokenRefresh()) response = await send();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }
    return response;
  }

  Future<dynamic> post(
    String path, {
    dynamic body,
    bool requiresAuth = false,
    Map<String, String>? headers,
    bool isRetry = false,
  }) async {
    return _sendRequest(
      () async {
        final requestHeaders = await _buildHeaders(
          requiresAuth: requiresAuth,
          extraHeaders: headers,
        );
        final uri = _parseUri(path);
        final jsonBody = body != null ? jsonEncode(body) : null;
        return await _client
            .post(uri, headers: requestHeaders, body: jsonBody)
            .timeout(ApiConfig.timeout);
      },
      requiresAuth: requiresAuth,
      retryFn: isRetry
          ? null
          : () => post(
                path,
                body: body,
                requiresAuth: requiresAuth,
                headers: headers,
                isRetry: true,
              ),
    );
  }

  Future<dynamic> put(
    String path, {
    dynamic body,
    bool requiresAuth = true,
    Map<String, String>? headers,
    bool isRetry = false,
  }) async {
    return _sendRequest(
      () async {
        final requestHeaders = await _buildHeaders(
          requiresAuth: requiresAuth,
          extraHeaders: headers,
        );
        final uri = _parseUri(path);
        final jsonBody = body != null ? jsonEncode(body) : null;
        return await _client
            .put(uri, headers: requestHeaders, body: jsonBody)
            .timeout(ApiConfig.timeout);
      },
      requiresAuth: requiresAuth,
      retryFn: isRetry
          ? null
          : () => put(
                path,
                body: body,
                requiresAuth: requiresAuth,
                headers: headers,
                isRetry: true,
              ),
    );
  }

  Future<dynamic> patch(
    String path, {
    dynamic body,
    bool requiresAuth = true,
    Map<String, String>? headers,
    bool isRetry = false,
  }) async {
    return _sendRequest(
      () async {
        final requestHeaders = await _buildHeaders(
          requiresAuth: requiresAuth,
          extraHeaders: headers,
        );
        final uri = _parseUri(path);
        final jsonBody = body != null ? jsonEncode(body) : null;
        return await _client
            .patch(uri, headers: requestHeaders, body: jsonBody)
            .timeout(ApiConfig.timeout);
      },
      requiresAuth: requiresAuth,
      retryFn: isRetry
          ? null
          : () => patch(
                path,
                body: body,
                requiresAuth: requiresAuth,
                headers: headers,
                isRetry: true,
              ),
    );
  }

  Future<dynamic> delete(
    String path, {
    dynamic body,
    bool requiresAuth = true,
    Map<String, String>? headers,
    bool isRetry = false,
  }) async {
    return _sendRequest(
      () async {
        final requestHeaders = await _buildHeaders(
          requiresAuth: requiresAuth,
          extraHeaders: headers,
        );
        final uri = _parseUri(path);
        final jsonBody = body != null ? jsonEncode(body) : null;
        return await _client
            .delete(uri, headers: requestHeaders, body: jsonBody)
            .timeout(ApiConfig.timeout);
      },
      requiresAuth: requiresAuth,
      retryFn: isRetry
          ? null
          : () => delete(
                path,
                body: body,
                requiresAuth: requiresAuth,
                headers: headers,
                isRetry: true,
              ),
    );
  }

  Future<dynamic> _sendRequest(
    Future<http.Response> Function() requestFn, {
    required bool requiresAuth,
    Future<dynamic> Function()? retryFn,
  }) async {
    try {
      final response = await requestFn();

      // Check if access token expired on protected request
      if (response.statusCode == 401 && requiresAuth && retryFn != null) {
        final refreshSuccess = await _handleTokenRefresh();
        if (refreshSuccess) {
          return await retryFn();
        } else {
          throw ApiException(
            message: 'Please sign in to continue.',
            statusCode: 401,
          );
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return {};
        return jsonDecode(response.body);
      } else {
        throw ApiException.fromResponse(response);
      }
    } on ApiException {
      rethrow;
    } on SocketException catch (e) {
      throw ApiException.fromNetworkError(e);
    } on TimeoutException catch (e) {
      throw ApiException.fromNetworkError(e);
    } on http.ClientException catch (e) {
      throw ApiException.fromNetworkError(e);
    } on FormatException catch (_) {
      throw ApiException(message: 'Invalid data format received from server.');
    } catch (e) {
      throw ApiException.fromNetworkError(e);
    }
  }

  Future<bool> _handleTokenRefresh() async {
    final activeRefresh = _refreshFuture;
    if (activeRefresh != null) {
      return activeRefresh;
    }

    late final Future<bool> refreshFuture;
    refreshFuture = _refreshTokens().whenComplete(() {
      if (identical(_refreshFuture, refreshFuture)) {
        _refreshFuture = null;
      }
    });
    _refreshFuture = refreshFuture;
    return refreshFuture;
  }

  Future<bool> _refreshTokens() async {
    final refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _storageService.clearAuthSession();
      return false;
    }

    final uri = Uri.parse('$_baseUrl${ApiConfig.refresh}');
    late final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(ApiConfig.timeout);
    } on SocketException catch (error) {
      throw ApiException.fromNetworkError(error);
    } on TimeoutException catch (error) {
      throw ApiException.fromNetworkError(error);
    } on http.ClientException catch (error) {
      throw ApiException.fromNetworkError(error);
    }

    if (response.statusCode == 401) {
      // A rejected refresh token is definitive; transient failures keep the
      // current credentials so the user can retry when the service returns.
      await _storageService.clearAuthSession();
      return false;
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ApiException.fromResponse(response);
    }

    late final dynamic data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
        message: 'The server returned an invalid token refresh response.',
        statusCode: 502,
      );
    }

    final newAccessToken = data is Map ? data['accessToken']?.toString() : null;
    final newRefreshToken = data is Map ? data['refreshToken']?.toString() : null;
    if (newAccessToken == null ||
        newAccessToken.isEmpty ||
        newRefreshToken == null ||
        newRefreshToken.isEmpty) {
      throw ApiException(
        message: 'The server returned an invalid token refresh response.',
        statusCode: 502,
      );
    }

    await _storageService.saveAccessToken(newAccessToken);
    await _storageService.saveRefreshToken(newRefreshToken);
    return true;
  }
}
