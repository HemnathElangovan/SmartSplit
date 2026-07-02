import 'package:smartsplit_app/core/network/json_utils.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return ApiResponse(
      success: JsonUtils.readBool(json['success']),
      message: JsonUtils.readString(json['message']),
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }
}
