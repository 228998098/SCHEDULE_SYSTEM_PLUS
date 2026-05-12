class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException($code): $message';
}

class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.code});
}

class RepositoryException extends AppException {
  const RepositoryException(super.message, {super.code});
}

class ValidationException extends AppException {
  final Map<String, String>? errors;

  const ValidationException(super.message, {this.errors, super.code});
}

class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code});
}

class SchedulingException extends AppException {
  const SchedulingException(super.message, {super.code});
}