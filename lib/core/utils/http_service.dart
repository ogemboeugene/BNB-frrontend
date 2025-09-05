import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

/// HTTP service class for API communication with Laravel backend
class HttpService {
  static HttpService? _instance;
  static HttpService get instance => _instance ??= HttpService._internal();

  late Dio _dio;
  final Logger _logger = Logger();
  String? _authToken;

  HttpService._internal() {
    _initializeDio();
  }

  /// Initialize Dio with base configuration and interceptors
  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: AppConstants.requestTimeoutSeconds),
      receiveTimeout: const Duration(seconds: AppConstants.requestTimeoutSeconds),
      sendTimeout: const Duration(seconds: AppConstants.requestTimeoutSeconds),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Request interceptor for adding auth token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add auth token if available
        if (_authToken != null) {
          options.headers['Authorization'] = 'Bearer $_authToken';
        }

        _logger.d('🚀 REQUEST[${options.method}] ${options.uri}');
        _logger.d('Headers: ${options.headers}');
        if (options.data != null) {
          _logger.d('Data: ${options.data}');
        }

        handler.next(options);
      },
      onResponse: (response, handler) {
        _logger.d('✅ RESPONSE[${response.statusCode}] ${response.requestOptions.uri}');
        _logger.d('Data: ${response.data}');
        handler.next(response);
      },
      onError: (error, handler) {
        _logger.e('❌ ERROR[${error.response?.statusCode}] ${error.requestOptions.uri}');
        _logger.e('Error: ${error.message}');
        if (error.response?.data != null) {
          _logger.e('Error Data: ${error.response?.data}');
        }

        // Handle specific error cases
        final exception = _handleDioError(error);
        handler.reject(DioException(
          requestOptions: error.requestOptions,
          error: exception,
          type: error.type,
          response: error.response,
        ));
      },
    ));

    // Load auth token from storage
    _loadAuthToken();
  }

  /// Load auth token from SharedPreferences
  Future<void> _loadAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _authToken = prefs.getString(AppConstants.authTokenKey);
      if (_authToken != null) {
        _logger.d('Auth token loaded from storage');
      }
    } catch (e) {
      _logger.e('Error loading auth token: $e');
    }
  }

  /// Set auth token for API requests
  void setAuthToken(String token) {
    _authToken = token;
    _logger.d('Auth token set');
  }

  /// Clear auth token
  void clearAuthToken() {
    _authToken = null;
    _logger.d('Auth token cleared');
  }

  /// Handle Dio errors and convert to custom exceptions
  ApiException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        if (error.error is SocketException) {
          return const NetworkException(
            message: 'No internet connection. Please check your network.',
          );
        }
        return const NetworkException();

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;

        switch (statusCode) {
          case 400:
            return ApiException(
              message: _extractErrorMessage(data) ?? 'Bad request',
              statusCode: statusCode,
              data: data,
            );

          case 401:
            return UnauthorizedException(
              message: _extractErrorMessage(data) ?? 'Session expired. Please login again.',
              statusCode: statusCode,
              data: data,
            );

          case 403:
            return ApiException(
              message: _extractErrorMessage(data) ?? 'Access forbidden',
              statusCode: statusCode,
              data: data,
            );

          case 404:
            return NotFoundException(
              message: _extractErrorMessage(data) ?? 'Resource not found',
              statusCode: statusCode,
              data: data,
            );

          case 422:
            return ValidationException(
              message: _extractErrorMessage(data) ?? 'Validation failed',
              statusCode: statusCode,
              data: data,
              errors: _extractValidationErrors(data),
            );

          case 500:
          case 502:
          case 503:
            return ServerException(
              message: _extractErrorMessage(data) ?? 'Server error. Please try again later.',
              statusCode: statusCode,
              data: data,
            );

          default:
            return ApiException(
              message: _extractErrorMessage(data) ?? 'An unexpected error occurred',
              statusCode: statusCode,
              data: data,
            );
        }

      case DioExceptionType.cancel:
        return const ApiException(message: 'Request cancelled');

      case DioExceptionType.unknown:
      default:
        return const ApiException(message: 'An unknown error occurred');
    }
  }

  /// Extract error message from response data
  String? _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] ?? data['error'] ?? data['detail'];
    }
    if (data is String) {
      return data;
    }
    return null;
  }

  /// Extract validation errors from response data
  Map<String, List<String>>? _extractValidationErrors(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('errors')) {
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        final result = <String, List<String>>{};
        errors.forEach((key, value) {
          if (value is List) {
            result[key] = value.map((e) => e.toString()).toList();
          } else {
            result[key] = [value.toString()];
          }
        });
        return result;
      }
    }
    return null;
  }

  /// GET request
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: options,
      );
      return _processResponse(response);
    } on DioException catch (e) {
      throw e.error as ApiException;
    }
  }

  /// POST request
  Future<Map<String, dynamic>> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _processResponse(response);
    } on DioException catch (e) {
      throw e.error as ApiException;
    }
  }

  /// PUT request
  Future<Map<String, dynamic>> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _processResponse(response);
    } on DioException catch (e) {
      throw e.error as ApiException;
    }
  }

  /// PATCH request
  Future<Map<String, dynamic>> patch(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _processResponse(response);
    } on DioException catch (e) {
      throw e.error as ApiException;
    }
  }

  /// DELETE request
  Future<Map<String, dynamic>> delete(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _processResponse(response);
    } on DioException catch (e) {
      throw e.error as ApiException;
    }
  }

  /// Upload file with progress tracking
  Future<Map<String, dynamic>> uploadFile(
    String endpoint,
    String filePath, {
    String fileKey = 'file',
    Map<String, dynamic>? additionalData,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        fileKey: await MultipartFile.fromFile(filePath),
        ...?additionalData,
      });

      final response = await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: onSendProgress,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      return _processResponse(response);
    } on DioException catch (e) {
      throw e.error as ApiException;
    }
  }

  /// Process response and handle potential errors
  Map<String, dynamic> _processResponse(Response response) {
    final data = response.data;
    
    if (data is Map<String, dynamic>) {
      return data;
    }
    
    if (data is String) {
      try {
        return json.decode(data) as Map<String, dynamic>;
      } catch (e) {
        return {'data': data};
      }
    }
    
    return {'data': data};
  }

  /// Download file
  Future<void> downloadFile(
    String endpoint,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _dio.download(
        endpoint,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw e.error as ApiException;
    }
  }

  /// Cancel all pending requests
  void cancelRequests([String? reason]) {
    _dio.clear();
    _logger.d('All requests cancelled: ${reason ?? 'No reason provided'}');
  }
}