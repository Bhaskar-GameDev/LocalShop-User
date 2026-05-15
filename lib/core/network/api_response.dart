class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? meta;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.meta,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      meta: json['meta'] as Map<String, dynamic>?,
    );
  }
}

class ApiError {
  final bool success;
  final String message;
  final String? error;
  final int statusCode;

  ApiError({
    required this.success,
    required this.message,
    this.error,
    required this.statusCode,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? 'An error occurred',
      error: json['error'] as String?,
      statusCode: json['statusCode'] as int? ?? 500,
    );
  }
}
