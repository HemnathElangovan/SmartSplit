class User {
  final String id;
  final String email;
  final String displayName;
  final String? phone;
  final String? avatarUrl;
  final bool emailVerified;
  final String? status;

  const User({
    required this.id,
    required this.email,
    required this.displayName,
    this.phone,
    this.avatarUrl,
    this.emailVerified = false,
    this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      phone: json['phone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      emailVerified: json['emailVerified'] as bool? ?? false,
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'emailVerified': emailVerified,
        'status': status,
      };
}
