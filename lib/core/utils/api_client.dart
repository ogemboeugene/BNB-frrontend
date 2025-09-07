import 'package:http/http.dart' as http;
import 'dart:convert';

/// API client wrapper using http for HTTP requests
/// This class provides a centralized interface for making API calls
class ApiClient {
  final http.Client _client;
  static ApiClient? _instance;
  
  ApiClient._internal() : _client = http.Client();
  
  static ApiClient get instance => _instance ??= ApiClient._internal();
  
  http.Client get client => _client;
  
  /// Get method
  Future<http.Response> get(
    String url, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) {
    Uri uri = Uri.parse(url);
    if (queryParameters != null) {
      uri = uri.replace(queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
    }
    
    return _client.get(uri, headers: headers);
  }
  
  /// Post method
  Future<http.Response> post(
    String url, {
    Map<String, String>? headers,
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) {
    Uri uri = Uri.parse(url);
    if (queryParameters != null) {
      uri = uri.replace(queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
    }
    
    String? encodedBody;
    if (body != null) {
      if (body is Map<String, dynamic>) {
        encodedBody = json.encode(body);
      } else if (body is String) {
        encodedBody = body;
      } else {
        encodedBody = body.toString();
      }
    }
    
    return _client.post(uri, headers: headers, body: encodedBody);
  }
  
  /// Put method
  Future<http.Response> put(
    String url, {
    Map<String, String>? headers,
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) {
    Uri uri = Uri.parse(url);
    if (queryParameters != null) {
      uri = uri.replace(queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
    }
    
    String? encodedBody;
    if (body != null) {
      if (body is Map<String, dynamic>) {
        encodedBody = json.encode(body);
      } else if (body is String) {
        encodedBody = body;
      } else {
        encodedBody = body.toString();
      }
    }
    
    return _client.put(uri, headers: headers, body: encodedBody);
  }
  
  /// Delete method
  Future<http.Response> delete(
    String url, {
    Map<String, String>? headers,
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) {
    Uri uri = Uri.parse(url);
    if (queryParameters != null) {
      uri = uri.replace(queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
    }
    
    String? encodedBody;
    if (body != null) {
      if (body is Map<String, dynamic>) {
        encodedBody = json.encode(body);
      } else if (body is String) {
        encodedBody = body;
      } else {
        encodedBody = body.toString();
      }
    }
    
    return _client.delete(uri, headers: headers, body: encodedBody);
  }
  
  /// Close the client
  void close() {
    _client.close();
  }
}
