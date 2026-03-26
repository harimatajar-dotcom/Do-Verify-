import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'api_endpoints.dart';
import 'api_exceptions.dart';

/// HTTP client wrapper for API calls
class ApiClient {
  late final http.Client _client;
  final Duration _timeout;

  ApiClient({
    http.Client? client,
    Duration? timeout,
  }) : _timeout = timeout ?? const Duration(seconds: 60) {
    if (client != null) {
      _client = client;
    } else {
      // Create custom HttpClient with better timeout handling
      final httpClient = HttpClient()
        ..connectionTimeout = const Duration(seconds: 30)
        ..idleTimeout = const Duration(seconds: 60);
      _client = IOClient(httpClient);
    }
  }

  /// GET request
  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse(ApiEndpoints.getFullUrl(endpoint));
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await _client
          .get(uri, headers: _buildHeaders(headers))
          .timeout(_timeout);

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// POST request
  Future<dynamic> post(
    String endpoint, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final uri = Uri.parse(ApiEndpoints.getFullUrl(endpoint));
    print('\x1B[33m[API] POST: $uri\x1B[0m');

    try {
      final response = await _client
          .post(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);

      print('\x1B[32m[API] Response: ${response.statusCode}\x1B[0m');
      return _handleResponse(response);
    } on SocketException catch (e) {
      print('\x1B[31m[API] SocketException: $e\x1B[0m');
      throw NetworkException();
    } on TimeoutException catch (e) {
      print('\x1B[31m[API] TimeoutException: $e\x1B[0m');
      throw ApiException(message: 'Connection timed out. Please check your internet connection.');
    } on http.ClientException catch (e) {
      print('\x1B[31m[API] ClientException: $e\x1B[0m');
      throw NetworkException();
    } on HandshakeException catch (e) {
      print('\x1B[31m[API] SSL HandshakeException: $e\x1B[0m');
      throw ApiException(message: 'SSL connection failed. Please check your network.');
    } catch (e) {
      print('\x1B[31m[API] Error: $e\x1B[0m');
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// PUT request
  Future<dynamic> put(
    String endpoint, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final uri = Uri.parse(ApiEndpoints.getFullUrl(endpoint));
      final response = await _client
          .put(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// PATCH request
  Future<dynamic> patch(
    String endpoint, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final uri = Uri.parse(ApiEndpoints.getFullUrl(endpoint));
      final response = await _client
          .patch(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// DELETE request
  Future<dynamic> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse(ApiEndpoints.getFullUrl(endpoint));
      final response = await _client
          .delete(uri, headers: _buildHeaders(headers))
          .timeout(_timeout);

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Build headers
  Map<String, String> _buildHeaders(Map<String, String>? additionalHeaders) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }

    return headers;
  }

  /// Handle response
  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    }

    switch (statusCode) {
      case 400:
        throw BadRequestException(
          message: body?['message'] ?? 'Bad request',
          data: body,
        );
      case 401:
        throw UnauthorizedException(message: body?['message']);
      case 404:
        throw NotFoundException(message: body?['message']);
      case 500:
      case 502:
      case 503:
        throw ServerException(
          message: body?['message'],
          statusCode: statusCode,
        );
      default:
        throw ApiException(
          message: body?['message'] ?? 'Unknown error occurred',
          statusCode: statusCode,
        );
    }
  }

  /// Close the client
  void dispose() {
    _client.close();
  }
}
