sealed class ApiReponse<T> {
  const ApiReponse();
}

class ApiSuccess<T> extends ApiReponse<T> {
  ApiSuccess({
    required this.data,
    required this.headers,
    required this.statusCode,
  });

  final T data;
  final Map<String, String> headers;
  final int statusCode;
}

class ApiError<T> extends ApiReponse<T> {
  final String message;
  final int? statusCode;
  final dynamic originalError;
  final NetWorkErrorType type;

  ApiError({
    required this.message,
    this.statusCode,
    this.originalError,
    required this.type,
  });
}

enum NetWorkErrorType {
  noConnection,
  timeout,
  notFound,
  unauthorized,
  serverError,
  badRequest,
  parseError,
  unknown,
}
