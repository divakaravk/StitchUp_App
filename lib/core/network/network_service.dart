import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../errors/app_exception.dart';
import '../utils/logger.dart';

/// Network service with retry logic, timeout handling, and connectivity checks
class NetworkService {
  final Connectivity _connectivity = Connectivity();
  
  // Configuration
  static const int maxRetries = 3;
  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration retryDelay = Duration(seconds: 2);
  
  /// Check if device has internet connectivity
  Future<bool> hasConnection() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      
      if (connectivityResult.contains(ConnectivityResult.none)) {
        return false;
      }
      
      // Verify actual internet access by pinging a reliable host
      try {
        final result = await InternetAddress.lookup('google.com')
            .timeout(const Duration(seconds: 5));
        return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      } catch (_) {
        return false;
      }
    } catch (e) {
      AppLogger.w('Failed to check connectivity', e);
      return false;
    }
  }
  
  /// Stream of connectivity changes
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.asyncMap((_) async {
      return await hasConnection();
    });
  }
  
  /// Execute network call with retry logic, timeout, and error handling
  Future<T> executeWithRetry<T>({
    required Future<T> Function() call,
    int? maxRetries,
    Duration? timeout,
    bool requiresConnection = true,
    String? operationName,
  }) async {
    final retries = maxRetries ?? NetworkService.maxRetries;
    final timeoutDuration = timeout ?? NetworkService.defaultTimeout;
    
    // Check connectivity first if required
    if (requiresConnection) {
      final hasConn = await hasConnection();
      if (!hasConn) {
        throw const NetworkException(
          'No internet connection',
          code: 'NO_CONNECTION',
        );
      }
    }
    
    int attempt = 0;
    Exception? lastException;
    
    while (attempt < retries) {
      try {
        AppLogger.d(
          '${operationName ?? "Network call"}: Attempt ${attempt + 1}/$retries',
        );
        
        // Execute with timeout
        final result = await call().timeout(
          timeoutDuration,
          onTimeout: () {
            throw TimeoutException(
              'Operation timed out after ${timeoutDuration.inSeconds}s',
              timeoutDuration,
            );
          },
        );
        
        AppLogger.i('${operationName ?? "Network call"}: Success');
        return result;
        
      } on TimeoutException catch (e, stack) {
        lastException = e;
        AppLogger.w(
          '${operationName ?? "Network call"}: Timeout on attempt ${attempt + 1}',
          e,
          stack,
        );
        
        if (attempt < retries - 1) {
          await _waitWithBackoff(attempt);
        }
        
      } on SocketException catch (e, stack) {
        lastException = e;
        AppLogger.w(
          '${operationName ?? "Network call"}: Socket error on attempt ${attempt + 1}',
          e,
          stack,
        );
        
        // Check if we still have connection
        final hasConn = await hasConnection();
        if (!hasConn) {
          throw const NetworkException(
            'Lost internet connection',
            code: 'CONNECTION_LOST',
          );
        }
        
        if (attempt < retries - 1) {
          await _waitWithBackoff(attempt);
        }
        
      } on HttpException catch (e, stack) {
        lastException = e;
        AppLogger.w(
          '${operationName ?? "Network call"}: HTTP error on attempt ${attempt + 1}',
          e,
          stack,
        );
        
        // Don't retry on client errors (4xx)
        if (e.message.contains('400') || 
            e.message.contains('401') || 
            e.message.contains('403') ||
            e.message.contains('404')) {
          throw NetworkException(
            e.message,
            code: 'HTTP_ERROR',
            originalError: e,
            stackTrace: stack,
          );
        }
        
        if (attempt < retries - 1) {
          await _waitWithBackoff(attempt);
        }
        
      } catch (e, stack) {
        lastException = e is Exception ? e : Exception(e.toString());
        AppLogger.w(
          '${operationName ?? "Network call"}: Error on attempt ${attempt + 1}',
          e,
          stack,
        );
        
        // Check if it's a network-related error
        final errorMessage = e.toString().toLowerCase();
        if (_isNetworkError(errorMessage)) {
          if (attempt < retries - 1) {
            await _waitWithBackoff(attempt);
          }
        } else {
          // Non-network error, don't retry
          rethrow;
        }
      }
      
      attempt++;
    }
    
    // All retries exhausted
    AppLogger.e(
      '${operationName ?? "Network call"}: All $retries attempts failed',
      lastException,
    );
    
    throw NetworkException(
      'Network request failed after $retries attempts',
      code: 'MAX_RETRIES_EXCEEDED',
      originalError: lastException,
    );
  }
  
  /// Wait with exponential backoff
  Future<void> _waitWithBackoff(int attempt) async {
    final delayMs = retryDelay.inMilliseconds * (1 << attempt);
    final delay = Duration(milliseconds: delayMs.clamp(0, 10000));
    AppLogger.d('Retrying in ${delay.inMilliseconds}ms...');
    await Future.delayed(delay);
  }
  
  /// Check if error message indicates a network issue
  bool _isNetworkError(String errorMessage) {
    return errorMessage.contains('network') ||
        errorMessage.contains('connection') ||
        errorMessage.contains('socket') ||
        errorMessage.contains('timeout') ||
        errorMessage.contains('failed host lookup') ||
        errorMessage.contains('no route to host');
  }
  
  /// Execute call without retry (for operations that shouldn't be retried)
  Future<T> executeOnce<T>({
    required Future<T> Function() call,
    Duration? timeout,
    String? operationName,
  }) async {
    final timeoutDuration = timeout ?? NetworkService.defaultTimeout;
    
    try {
      AppLogger.d('${operationName ?? "Network call"}: Executing once');
      
      return await call().timeout(
        timeoutDuration,
        onTimeout: () {
          throw TimeoutException(
            'Operation timed out after ${timeoutDuration.inSeconds}s',
            timeoutDuration,
          );
        },
      );
    } catch (e, stack) {
      AppLogger.e('${operationName ?? "Network call"}: Failed', e, stack);
      rethrow;
    }
  }
}
