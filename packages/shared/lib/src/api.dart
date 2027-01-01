/// The start of every API path.
const apiPrefix = '/api/v1';

/// An error returned by the API.
final class ApiError {
  const ApiError({required this.code, required this.message});

  factory ApiError.fromJson(Map<String, Object?> json) => switch (json) {
    {'code': final String code, 'message': final String message} => ApiError(
      code: code,
      message: message,
    ),
    _ => throw const FormatException('Not an API error.'),
  };

  /// A fixed code for programs.
  final String code;

  /// A plain message for people.
  final String message;

  Map<String, Object?> toJson() => {'code': code, 'message': message};

  @override
  bool operator ==(Object other) =>
      other is ApiError && other.code == code && other.message == message;

  @override
  int get hashCode => Object.hash(code, message);

  @override
  String toString() => 'ApiError($code): $message';
}
