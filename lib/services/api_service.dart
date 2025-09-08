// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../services/token_service.dart';
import '../models/user.dart';
import '../models/bnb.dart';
import '../models/pagination.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Get headers with optional authentication
  Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': ApiConfig.contentType,
      'Accept': ApiConfig.acceptHeader,
    };

    if (includeAuth) {
      final token = await TokenService.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Handle HTTP response
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      final errorBody = json.decode(response.body);
      throw HttpException(
        'HTTP ${response.statusCode}: ${errorBody['message'] ?? 'Unknown error'}',
      );
    }
  }

  // Authentication methods
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String role = 'user',
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: await _getHeaders(includeAuth: false),
      body: json.encode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'role': role,
      }),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    await TokenService.saveToken(data['data']['access_token']);
    return User.fromJson(data['data']);
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: await _getHeaders(includeAuth: false),
      body: json.encode({
        'email': email,
        'password': password,
      }),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    await TokenService.saveToken(data['data']['access_token']);
    return User.fromJson(data['data']['user']);
  }

  Future<bool> logout() async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/logout'),
        headers: await _getHeaders(),
        body: json.encode({}),
      ).timeout(ApiConfig.timeout);
      
      final data = _handleResponse(response);
      return data['success'] ?? false;
    } catch (error) {
      // Return true even if server logout fails - local cleanup will happen
      return true;
    } finally {
      await TokenService.removeToken();
    }
  }

  Future<User> getProfile() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
      headers: await _getHeaders(),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return User.fromJson(data['data']['user']);
  }

  // BNB methods
  Future<PaginatedBNBResponse> getBNBs({
    int page = 1,
    int perPage = 15,
    bool? availability,
    String? location,
    double? minPrice,
    double? maxPrice,
    String? name,
    String? sortBy,
    String? sortDirection,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };

    if (availability != null) queryParams['availability'] = availability.toString();
    if (location != null) queryParams['location'] = location;
    if (minPrice != null) queryParams['min_price'] = minPrice.toString();
    if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
    if (name != null) queryParams['name'] = name;
    if (sortBy != null) queryParams['sort_by'] = sortBy;
    if (sortDirection != null) queryParams['sort_direction'] = sortDirection;

    final uri = Uri.parse('${ApiConfig.baseUrl}/bnbs').replace(
      queryParameters: queryParams,
    );

    final response = await http.get(
      uri,
      headers: await _getHeaders(includeAuth: false),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return PaginatedBNBResponse.fromJson(data);
  }

  Future<BNB> getBNB(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/bnbs/$id'),
      headers: await _getHeaders(includeAuth: false),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return BNB.fromJson(data['data']);
  }

  Future<BNB> createBNB({
    required String name,
    required String location,
    required double pricePerNight,
    bool availability = true,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/bnbs'),
      headers: await _getHeaders(),
      body: json.encode({
        'name': name,
        'location': location,
        'price_per_night': pricePerNight,
        'availability': availability,
      }),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return BNB.fromJson(data['data']);
  }

  Future<BNB> updateBNB(int id, {
    String? name,
    String? location,
    double? pricePerNight,
    bool? availability,
  }) async {
    final updateData = <String, dynamic>{};
    if (name != null) updateData['name'] = name;
    if (location != null) updateData['location'] = location;
    if (pricePerNight != null) updateData['price_per_night'] = pricePerNight;
    if (availability != null) updateData['availability'] = availability;

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/bnbs/$id'),
      headers: await _getHeaders(),
      body: json.encode(updateData),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    return BNB.fromJson(data['data']);
  }

  Future<void> deleteBNB(int id) async {
    await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/bnbs/$id'),
      headers: await _getHeaders(),
    ).timeout(ApiConfig.timeout);
  }

  // Health check
  Future<Map<String, dynamic>> checkHealth() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/health'),
      headers: await _getHeaders(includeAuth: false),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }
}
