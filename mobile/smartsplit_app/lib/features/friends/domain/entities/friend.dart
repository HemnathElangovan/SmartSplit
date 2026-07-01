import 'package:smartsplit_app/core/network/json_utils.dart';

class Friend {
  final String id;
  final String friendUserId;
  final String displayName;
  final String? email;
  final String? avatarUrl;
  final DateTime? friendsSince;

  const Friend({
    required this.id,
    required this.friendUserId,
    required this.displayName,
    this.email,
    this.avatarUrl,
    this.friendsSince,
  });

  factory Friend.fromJson(Map<String, dynamic> json) {
    return Friend(
      id: JsonUtils.readString(json['id']),
      friendUserId: JsonUtils.readString(json['friendUserId']),
      displayName: JsonUtils.readString(json['displayName']),
      email: JsonUtils.readNullableString(json['email']),
      avatarUrl: JsonUtils.readNullableString(json['avatarUrl']),
      friendsSince: JsonUtils.readDateTime(json['friendsSince']),
    );
  }
}
