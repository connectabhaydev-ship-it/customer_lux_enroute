/// Base for every exception the network layer throws.
/// `toString()` returns the user-facing message, so blocs can show `e.toString()`.
class AppExceptions implements Exception {
  AppExceptions(this.message, [this.prefix = '']);

  final String message;
  final String prefix;

  @override
  String toString() => prefix.isEmpty ? message : '$prefix $message';
}

/// Timeout, connection error or other transport failure.
class FetchDataException extends AppExceptions {
  FetchDataException([String? message]) : super(message ?? '');
}

/// 400
class BadRequestException extends AppExceptions {
  BadRequestException([String? message]) : super(message ?? '');
}

/// 401
class UnAuthorizedException extends AppExceptions {
  UnAuthorizedException([String? message]) : super(message ?? '');
}

/// 403
class ForbiddenException extends AppExceptions {
  ForbiddenException([String? message]) : super(message ?? '');
}

/// 404
class NotFoundException extends AppExceptions {
  NotFoundException([String? message]) : super(message ?? '');
}

/// 409
class ConflictException extends AppExceptions {
  ConflictException([String? message]) : super(message ?? '');
}

/// 413
class RequestEntityTooLargeException extends AppExceptions {
  RequestEntityTooLargeException([String? message]) : super(message ?? '');
}

/// 422
class ValidationException extends AppExceptions {
  ValidationException([String? message]) : super(message ?? '');
}

/// 429
class TooManyRequestsException extends AppExceptions {
  TooManyRequestsException([String? message]) : super(message ?? '');
}

/// 5xx
class InternalServerErrorException extends AppExceptions {
  InternalServerErrorException([String? message]) : super(message ?? '');
}

/// Response body could not be parsed.
/// Not named `FormatException` so it does not shadow `dart:core`.
class DataFormatException extends AppExceptions {
  DataFormatException([String? message]) : super(message ?? '');
}

/// The request was cancelled through its `CancelToken`. Blocs should ignore it.
class RequestCancelledException extends AppExceptions {
  RequestCancelledException([String? message]) : super(message ?? '');
}
