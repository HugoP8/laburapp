import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import 'helpers.dart';

enum ErrorType {
  network,
  authentication,
  validation,
  permission,
  server,
  unknown,
}

class AppError {
  final String message;
  final ErrorType type;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppError({
    required this.message,
    required this.type,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  factory AppError.network([String? message]) {
    return AppError(
      message: message ?? AppConstants.networkError,
      type: ErrorType.network,
    );
  }

  factory AppError.authentication([String? message]) {
    return AppError(
      message: message ?? AppConstants.invalidCredentials,
      type: ErrorType.authentication,
    );
  }

  factory AppError.validation(String message) {
    return AppError(
      message: message,
      type: ErrorType.validation,
    );
  }

  factory AppError.permission(String message) {
    return AppError(
      message: message,
      type: ErrorType.permission,
    );
  }

  factory AppError.server([String? message]) {
    return AppError(
      message: message ?? 'Error del servidor',
      type: ErrorType.server,
    );
  }

  factory AppError.unknown([String? message]) {
    return AppError(
      message: message ?? AppConstants.unknownError,
      type: ErrorType.unknown,
    );
  }

  factory AppError.fromException(dynamic exception, [StackTrace? stackTrace]) {
    if (exception is AppError) {
      return exception;
    }

    String message;
    ErrorType type;

    if (Helpers.isNetworkError(exception)) {
      message = AppConstants.networkError;
      type = ErrorType.network;
    } else if (exception.toString().contains('authentication') ||
               exception.toString().contains('unauthorized')) {
      message = AppConstants.invalidCredentials;
      type = ErrorType.authentication;
    } else if (exception.toString().contains('permission')) {
      message = 'Error de permisos';
      type = ErrorType.permission;
    } else {
      message = exception.toString().isNotEmpty
        ? exception.toString()
        : AppConstants.unknownError;
      type = ErrorType.unknown;
    }

    return AppError(
      message: message,
      type: type,
      originalError: exception,
      stackTrace: stackTrace,
    );
  }

  @override
  String toString() {
    return 'AppError(type: $type, message: $message, code: $code)';
  }
}

class ErrorHandler {
  static void handleError(
    dynamic error,
    StackTrace? stackTrace, {
    String? context,
  }) {
    final appError = error is AppError
      ? error
      : AppError.fromException(error, stackTrace);

    // Log the error
    _logError(appError, context);

    // In debug mode, also print to console
    if (kDebugMode) {
      debugPrint('Error in $context: ${appError.message}');
      if (appError.stackTrace != null) {
        debugPrint('Stack trace: ${appError.stackTrace}');
      }
    }
  }

  static void _logError(AppError error, String? context) {
    // In a real app, you would send this to a logging service
    // like Firebase Crashlytics, Sentry, etc.
    Helpers.debugLog('ERROR [$context]: ${error.message}');
  }

  static void showErrorSnackBar(BuildContext context, dynamic error) {
    final appError = error is AppError
      ? error
      : AppError.fromException(error);

    Helpers.showSnackBar(context, appError.message, isError: true);
  }

  static void showErrorDialog(BuildContext context, dynamic error, {String? title}) {
    final appError = error is AppError
      ? error
      : AppError.fromException(error);

    Helpers.showErrorDialog(
      context,
      title ?? 'Error',
      appError.message,
    );
  }

  static Future<T?> handleAsyncOperation<T>(
    Future<T> Function() operation, {
    String? context,
    T? defaultValue,
    Function(AppError)? onError,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      final appError = AppError.fromException(error, stackTrace);
      handleError(appError, stackTrace, context: context);

      if (onError != null) {
        onError(appError);
      }

      return defaultValue;
    }
  }

  static T? handleSyncOperation<T>(
    T Function() operation, {
    String? context,
    T? defaultValue,
    Function(AppError)? onError,
  }) {
    try {
      return operation();
    } catch (error, stackTrace) {
      final appError = AppError.fromException(error, stackTrace);
      handleError(appError, stackTrace, context: context);

      if (onError != null) {
        onError(appError);
      }

      return defaultValue;
    }
  }

  static Widget errorWidget(dynamic error, {VoidCallback? onRetry}) {
    final appError = error is AppError
      ? error
      : AppError.fromException(error);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getErrorIcon(appError.type),
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              _getErrorTitle(appError.type),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              appError.message,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _getErrorIcon(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off;
      case ErrorType.authentication:
        return Icons.lock;
      case ErrorType.validation:
        return Icons.error_outline;
      case ErrorType.permission:
        return Icons.security;
      case ErrorType.server:
        return Icons.error;
      case ErrorType.unknown:
        return Icons.error;
    }
  }

  static String _getErrorTitle(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return 'Error de Conexión';
      case ErrorType.authentication:
        return 'Error de Autenticación';
      case ErrorType.validation:
        return 'Error de Validación';
      case ErrorType.permission:
        return 'Error de Permisos';
      case ErrorType.server:
        return 'Error del Servidor';
      case ErrorType.unknown:
        return 'Error Inesperado';
    }
  }
}

// Global error boundary widget
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(dynamic error)? errorBuilder;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  dynamic _error;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.errorBuilder?.call(_error) ??
        ErrorHandler.errorWidget(_error, onRetry: _reset);
    }

    return widget.child;
  }

  void _reset() {
    setState(() {
      _error = null;
    });
  }

  @override
  void didUpdateWidget(ErrorBoundary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child != oldWidget.child) {
      _reset();
    }
  }
}

// Extension to add error handling to providers
extension ProviderErrorHandling on ChangeNotifier {
  void handleProviderError(dynamic error, StackTrace? stackTrace, String operation) {
    ErrorHandler.handleError(error, stackTrace, context: '$runtimeType.$operation');
  }
}

// Utility class for handling specific API errors
class ApiErrorHandler {
  static AppError handleResponse(int statusCode, String? message) {
    switch (statusCode) {
      case 400:
        return AppError.validation(message ?? 'Solicitud inválida');
      case 401:
        return AppError.authentication(message ?? AppConstants.invalidCredentials);
      case 403:
        return AppError.permission(message ?? 'No tienes permisos para esta acción');
      case 404:
        return AppError.server(message ?? 'Recurso no encontrado');
      case 408:
        return AppError.network(message ?? 'Tiempo de espera agotado');
      case 429:
        return AppError.server(message ?? 'Demasiadas solicitudes. Intenta más tarde');
      case 500:
      case 502:
      case 503:
      case 504:
        return AppError.server(message ?? 'Error del servidor. Intenta más tarde');
      default:
        return AppError.unknown(message);
    }
  }
}

// Custom exception types
class AuthenticationException implements Exception {
  final String message;
  AuthenticationException(this.message);

  @override
  String toString() => message;
}

class ValidationException implements Exception {
  final String message;
  ValidationException(this.message);

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);

  @override
  String toString() => message;
}

class PermissionException implements Exception {
  final String message;
  PermissionException(this.message);

  @override
  String toString() => message;
}

class ServerException implements Exception {
  final String message;
  final int? statusCode;
  ServerException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}