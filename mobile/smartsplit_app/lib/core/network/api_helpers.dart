import 'package:smartsplit_app/core/network/api_response.dart';
import 'package:smartsplit_app/core/network/page_response.dart';

T parseData<T>(
  dynamic responseData,
  T Function(Map<String, dynamic>) fromJson,
) {
  final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
    responseData as Map<String, dynamic>,
    (json) => json as Map<String, dynamic>,
  );
  if (!apiResponse.success || apiResponse.data == null) {
    throw Exception(apiResponse.message.isNotEmpty
        ? apiResponse.message
        : 'Request failed');
  }
  return fromJson(apiResponse.data!);
}

List<T> parseListData<T>(
  dynamic responseData,
  T Function(Map<String, dynamic>) fromJson,
) {
  final apiResponse = ApiResponse<List<dynamic>>.fromJson(
    responseData as Map<String, dynamic>,
    (json) => json as List<dynamic>,
  );
  if (!apiResponse.success || apiResponse.data == null) {
    throw Exception(apiResponse.message.isNotEmpty
        ? apiResponse.message
        : 'Request failed');
  }
  return apiResponse.data!
      .map((e) => fromJson(e as Map<String, dynamic>))
      .toList();
}

PageResponse<T> parsePageData<T>(
  dynamic responseData,
  T Function(Map<String, dynamic>) fromJson,
) {
  final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
    responseData as Map<String, dynamic>,
    (json) => json as Map<String, dynamic>,
  );
  if (!apiResponse.success || apiResponse.data == null) {
    throw Exception(apiResponse.message.isNotEmpty
        ? apiResponse.message
        : 'Request failed');
  }
  return PageResponse.fromJson(apiResponse.data!, fromJson);
}

void parseVoidData(dynamic responseData) {
  final apiResponse = ApiResponse<dynamic>.fromJson(
    responseData as Map<String, dynamic>,
    (json) => json,
  );
  if (!apiResponse.success) {
    throw Exception(apiResponse.message.isNotEmpty
        ? apiResponse.message
        : 'Request failed');
  }
}
