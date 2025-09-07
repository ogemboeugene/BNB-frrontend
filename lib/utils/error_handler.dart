// lib/utils/error_handler.dart
import 'dart:io';
import 'dart:async';

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is SocketException) {
      return 'No internet connection. Please check your network.';
    } else if (error is TimeoutException) {
      return 'Request timeout. Please try again.';
    } else if (error is HttpException) {
      return _parseHttpError(error.message);
    } else if (error is FormatException) {
      return 'Invalid data format received from server.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  static String _parseHttpError(String message) {
    if (message.contains('401')) {
      return 'Authentication required. Please login again.';
    } else if (message.contains('403')) {
      return 'Access denied. You don\'t have permission for this action.';
    } else if (message.contains('404')) {
      return 'Resource not found.';
    } else if (message.contains('422')) {
      return 'Invalid input data. Please check your information.';
    } else if (message.contains('500')) {
      return 'Server error. Please try again later.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}
