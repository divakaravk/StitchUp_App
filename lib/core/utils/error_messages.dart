import '../errors/app_exception.dart';
import 'logger.dart';

/// Utility class for handling and displaying error messages to users
class ErrorMessages {
  /// Show error message to user via SnackBar
  static String getUserMessage(dynamic error) {
    return ErrorHandler.getUserMessage(error);
  }

  /// Log error and return user-friendly message
  static String handleAndLog(
    dynamic error, {
    StackTrace? stackTrace,
    String? context,
  }) {
    final appException = ErrorHandler.toAppException(
      error,
      stackTrace: stackTrace,
      context: context,
    );

    // Log the error with context
    AppLogger.e(
      context ?? 'Error occurred',
      appException.originalError ?? appException,
      appException.stackTrace ?? stackTrace,
    );

    return appException.userMessage;
  }

  /// Common error messages
  static const String networkError = 'Network error. Please check your internet connection.';
  static const String authenticationError = 'Authentication failed. Please sign in again.';
  static const String dataError = 'An error occurred while processing your request.';
  static const String validationError = 'Please check your input and try again.';
  static const String unknownError = 'An unexpected error occurred. Please try again.';
  static const String notFoundError = 'The requested item could not be found.';
  static const String permissionError = 'You do not have permission to perform this action.';
}

