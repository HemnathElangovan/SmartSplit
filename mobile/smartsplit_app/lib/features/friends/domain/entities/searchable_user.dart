import 'package:smartsplit_app/core/network/json_utils.dart';

class SearchableUser {
  final String id;
  final String? username;
  final String displayName;
  final String email;
  final String? phone;
  final String? avatarUrl;

  const SearchableUser({
    required this.id,
    this.username,
    required this.displayName,
    required this.email,
    this.phone,
    this.avatarUrl,
  });

  factory SearchableUser.fromJson(Map<String, dynamic> json) {
    return SearchableUser(
      id: JsonUtils.readString(json['id']),
      username: JsonUtils.readNullableString(json['username']),
      displayName: JsonUtils.readString(json['displayName']),
      email: JsonUtils.readString(json['email']),
      phone: JsonUtils.readNullableString(json['phone']),
      avatarUrl: JsonUtils.readNullableString(json['avatarUrl']),
    );
  }
}
