/// Excepciones personalizadas de la aplicación
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'AppException: $message${code != null ? " (code: $code)" : ""}';
}

/// Error de base de datos
class DatabaseException extends AppException {
  DatabaseException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
          message: message,
          code: code,
          originalError: originalError,
        );
}

/// Error de validación
class ValidationException extends AppException {
  ValidationException({
    required String message,
    String? field,
    dynamic originalError,
  }) : super(
          message: message,
          code: field,
          originalError: originalError,
        );
}

/// Error de red/conexión
class NetworkException extends AppException {
  NetworkException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
          message: message,
          code: code,
          originalError: originalError,
        );
}

/// Error de almacenamiento de archivos
class StorageException extends AppException {
  StorageException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
          message: message,
          code: code,
          originalError: originalError,
        );
}

/// Error de operación no encontrada
class NotFoundException extends AppException {
  NotFoundException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(
          message: message,
          code: code,
          originalError: originalError,
        );
}

/// Error desconocido
class UnknownException extends AppException {
  UnknownException({
    required String message,
    dynamic originalError,
  }) : super(
          message: message,
          originalError: originalError,
        );
}
