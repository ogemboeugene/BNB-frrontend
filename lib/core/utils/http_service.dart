import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

/// HTTP service class for API communication
class HttpService {
  static HttpService? _instance;
  static HttpService get instance => _instance ??= HttpService._internal();

  final Logger _logger = Logger();
  String? _authToken;
  late Map<String, String> _defaultHeaders;

  HttpService._internal() {
    _initializeHeaders();
  }

  void _initializeHeaders() {
    _defaultHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Map<String, String> _getHeaders([Map<String, String>? additionalHeaders]) {
    final headers = Map<String, String>.from(_defaultHeaders);
    
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    
    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }
    
    return headers;
  }

  void _logRequest(String method, String url, Map<String, String> headers, [dynamic body]) {
    _logger.d('🚀 REQUEST[$method] $url');
    if (body != null) {
      _logger.d('Body: $body');
    }
  }

  void _logResponse(http.Response response) {
    _logger.d('✅ RESPONSE[${response.statusCode}] ${response.request?.url}');
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    _logResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return json.decode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw ApiException(message: 'Failed to parse response: $e');
      }
    } else {
      throw ApiException(message: 'HTTP ${response.statusCode}: ${response.reasonPhrase}');
    }
  }

  Future<void> _loadAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _authToken = prefs.getString(AppConstants.authTokenKey);
    } catch (e) {
      _logger.e('Error loading auth token: $e');
    }
  }

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      String url = '${AppConstants.baseUrl}$endpoint';
      
      if (queryParameters != null && queryParameters.isNotEmpty) {
        final query = Uri(queryParameters: queryParameters).query;
        url = '$url?$query';
      }

      final requestHeaders = _getHeaders(headers);
      _logRequest('GET', url, requestHeaders);

      final response = await http.get(
        Uri.parse(url),
        headers: requestHeaders,
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(message: 'No internet connection');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: $e');
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final url = '${AppConstants.baseUrl}$endpoint';
      final requestHeaders = _getHeaders(headers);
      final body = data != null ? json.encode(data) : null;
      
      _logRequest('POST', url, requestHeaders, body);

      final response = await http.post(
        Uri.parse(url),
        headers: requestHeaders,
        body: body,
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(message: 'No internet connection');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: $e');
    }
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final url = '${AppConstants.baseUrl}$endpoint';
      final requestHeaders = _getHeaders(headers);
      final body = data != null ? json.encode(data) : null;
      
      _logRequest('PUT', url, requestHeaders, body);

      final response = await http.put(
        Uri.parse(url),
        headers: requestHeaders,
        body: body,
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(message: 'No internet connection');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: $e');
    }
  }

  Future<Map<String, dynamic>> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final url = '${AppConstants.baseUrl}$endpoint';
      final requestHeaders = _getHeaders(headers);
      
      _logRequest('DELETE', url, requestHeaders);

      final response = await http.delete(
        Uri.parse(url),
        headers: requestHeaders,
      ).timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(message: 'No internet connection');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: $e');
    }
  }

  Future<void> init() async {
    await _loadAuthToken();
  }

  void cancelRequests([String? reason]) {
    // Placeholder for compatibility
  }
}
