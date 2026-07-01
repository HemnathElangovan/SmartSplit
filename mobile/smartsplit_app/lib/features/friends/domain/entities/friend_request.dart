import 'package:smartsplit_app/core/network/json_utils.dart';

class FriendRequest {
  final String id;
  final String senderId;
  final String receiverId;
  final String senderDisplayName;
  final String? senderEmail;
  final String? senderAvatarUrl;
  final String status;
  final String? message;
  final DateTime? createdAt;

  const FriendRequest({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.senderDisplayName,
    this.senderEmail,
    this.senderAvatarUrl,
    required this.status,
    this.message,
    this.createdAt,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    return FriendRequest(
      id: JsonUtils.readString(json['id']),
      senderId: JsonUtils.readString(json['senderId']),
      receiverId: JsonUtils.readString(json['receiverId']),
      senderDisplayName:
          JsonUtils.readString(json['senderDisplayName'], fallback: 'Unknown'),
      senderEmail: JsonUtils.readNullableString(json['senderEmail']),
      senderAvatarUrl: JsonUtils.readNullableString(json['senderAvatarUrl']),
      status: JsonUtils.readString(json['status'], fallback: 'PENDING'),
      message: JsonUtils.readNullableString(json['message']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}
