/// Base exception class for all application errors
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException(
    this.message, {
    this.code,
    this.originalError,
    this.stackTrace,
  });

  /// User-friendly error message
  String get userMessage => message;

  @override
  String toString() => message;
}

/// Network/API related errors
class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });
  
  /// Check if this is an offline error
  bool get isOffline {
    return code == 'NO_CONNECTION' || 
           code == 'CONNECTION_LOST' ||
           message.toLowerCase().contains('no internet') ||
           message.toLowerCase().contains('no connection');
  }
  
  /// Check if this is a timeout error
  bool get isTimeout {
    return message.toLowerCase().contains('timeout') ||
           message.toLowerCase().contains('timed out');
  }
  
  /// Check if retry is recommended
  bool get shouldRetry {
    return isOffline || isTimeout || code == 'MAX_RETRIES_EXCEEDED';
  }

  @override
  String get userMessage {
    if (code == 'NO_CONNECTION' || code == 'CONNECTION_LOST') {
      return 'No internet connection. Please check your network and try again.';
    }
    if (isTimeout) {
      return 'Connection timeout. The server took too long to respond. Please try again.';
    }
    if (code == 'MAX_RETRIES_EXCEEDED') {
      return 'Unable to connect after multiple attempts. Please check your connection and try again.';
    }
    if (message.contains('connection') || message.contains('network')) {
      return 'Network error. Please check your internet connection and try again.';
    }
    return 'Unable to connect to the server. Please try again later.';
  }
}

/// Authentication related errors
class AuthenticationException extends AppException {
  const AuthenticationException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });

  @override
  String get userMessage {
    if (message.contains('invalid') || message.contains('Invalid')) {
      return 'Invalid email or password. Please try again.';
    }
    if (message.contains('not authenticated') || message.contains('unauthorized')) {
      return 'You are not logged in. Please sign in to continue.';
    }
    if (message.contains('expired') || message.contains('token')) {
      return 'Your session has expired. Please sign in again.';
    }
    return 'Authentication failed. Please try again.';
  }
}

/// Data validation errors
class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });

  @override
  String get userMessage => message; // Validation messages are already user-friendly
}

/// Database/data access errors
class DataException extends AppException {
  const DataException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });

  @override
  String get userMessage {
    if (message.contains('not found') || message.contains('does not exist')) {
      return 'The requested item could not be found.';
    }
    if (message.contains('duplicate') || message.contains('already exists')) {
      return 'This item already exists.';
    }
    if (message.contains('constraint') || message.contains('violation')) {
      return 'Invalid data. Please check your input and try again.';
    }
    return 'An error occurred while saving data. Please try again.';
  }
}

/// Permission/authorization errors
class PermissionException extends AppException {
  const PermissionException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });

  @override
  String get userMessage => 'You do not have permission to perform this action.';
}

/// Unknown/unexpected errors
class UnknownException extends AppException {
  const UnknownException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });

  @override
  String get userMessage => 'An unexpected error occurred. Please try again or contact support if the problem persists.';
}

/// Error utility class for converting exceptions to user-friendly messages
class ErrorHandler {
  /// Convert any error to AppException
  static AppException toAppException(
    dynamic error, {
    StackTrace? stackTrace,
    String? context,
  }) {
    if (error is AppException) {
      return error;
    }

    final errorMessage = error?.toString() ?? 'Unknown error occurred';
    final fullMessage = context != null ? '$context: $errorMessage' : errorMessage;

    // Try to categorize based on error message
    final lowerMessage = errorMessage.toLowerCase();

    if (lowerMessage.contains('network') ||
        lowerMessage.contains('connection') ||
        lowerMessage.contains('timeout') ||
        lowerMessage.contains('socket')) {
      return NetworkException(
        fullMessage,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    if (lowerMessage.contains('auth') ||
        lowerMessage.contains('login') ||
        lowerMessage.contains('unauthorized') ||
        lowerMessage.contains('token') ||
        lowerMessage.contains('session')) {
      return AuthenticationException(
        fullMessage,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    if (lowerMessage.contains('validation') ||
        lowerMessage.contains('invalid') ||
        lowerMessage.contains('required')) {
      return ValidationException(
        fullMessage,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    if (lowerMessage.contains('not found') ||
        lowerMessage.contains('does not exist') ||
        lowerMessage.contains('duplicate') ||
        lowerMessage.contains('constraint')) {
      return DataException(
        fullMessage,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    if (lowerMessage.contains('permission') ||
        lowerMessage.contains('forbidden') ||
        lowerMessage.contains('access denied')) {
      return PermissionException(
        fullMessage,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    return UnknownException(
      fullMessage,
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  /// Get user-friendly message from any error
  static String getUserMessage(dynamic error) {
    if (error is AppException) {
      return error.userMessage;
    }
    return toAppException(error).userMessage;
  }

  /// Log error and return user-friendly message
  static String handleError(
    dynamic error, {
    StackTrace? stackTrace,
    String? context,
  }) {
    final appException = toAppException(error, stackTrace: stackTrace, context: context);
    
    // Import logger here to avoid circular dependency
    // This will be called from places that already import logger
    return appException.userMessage;
  }
}

