import 'package:smartsplit_app/core/network/json_utils.dart';

class PageResponse<T> {
  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool first;
  final bool last;

  const PageResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.first,
    required this.last,
  });

  factory PageResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final rawContent = json['content'] as List<dynamic>? ?? [];
    return PageResponse(
      content: rawContent
          .map((e) => fromJsonT(e as Map<String, dynamic>))
          .toList(),
      page: JsonUtils.readInt(json['page']),
      size: JsonUtils.readInt(json['size'], fallback: rawContent.length),
      totalElements:
          JsonUtils.readInt(json['totalElements'], fallback: rawContent.length),
      totalPages: JsonUtils.readInt(json['totalPages'], fallback: 1),
      first: JsonUtils.readBool(json['first'], fallback: true),
      last: JsonUtils.readBool(json['last'], fallback: true),
    );
  }

  static PageResponse<T> empty<T>() => PageResponse<T>(
        content: [],
        page: 0,
        size: 0,
        totalElements: 0,
        totalPages: 0,
        first: true,
        last: true,
      );
}
