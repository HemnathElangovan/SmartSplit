class PersonalBalance {
  final String userId;
  final double totalOwedToMe;
  final double totalIOwe;
  final double netBalance;
  final String currency;
  final DateTime? updatedAt;

  const PersonalBalance({
    required this.userId,
    required this.totalOwedToMe,
    required this.totalIOwe,
    required this.netBalance,
    required this.currency,
    this.updatedAt,
  });

  factory PersonalBalance.fromJson(Map<String, dynamic> json) {
    return PersonalBalance(
      userId: json['userId'] as String,
      totalOwedToMe: (json['totalOwedToMe'] as num?)?.toDouble() ?? 0,
      totalIOwe: (json['totalIOwe'] as num?)?.toDouble() ?? 0,
      netBalance: (json['netBalance'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }
}

class FriendBalance {
  final String friendUserId;
  final double balance;
  final String currency;
  final String direction;
  final DateTime? updatedAt;

  const FriendBalance({
    required this.friendUserId,
    required this.balance,
    required this.currency,
    required this.direction,
    this.updatedAt,
  });

  factory FriendBalance.fromJson(Map<String, dynamic> json) {
    return FriendBalance(
      friendUserId: json['friendUserId'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      direction: json['direction'] as String? ?? 'EVEN',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  bool get owesMe => direction == 'OWED_TO_ME';
  bool get iOwe => direction == 'I_OWE';
}

class GroupBalanceEntry {
  final String debtorId;
  final String creditorId;
  final double amount;
  final String currency;
  final DateTime? updatedAt;

  const GroupBalanceEntry({
    required this.debtorId,
    required this.creditorId,
    required this.amount,
    required this.currency,
    this.updatedAt,
  });

  factory GroupBalanceEntry.fromJson(Map<String, dynamic> json) {
    return GroupBalanceEntry(
      debtorId: json['debtorId'] as String,
      creditorId: json['creditorId'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }
}

class GroupBalance {
  final String groupId;
  final String currency;
  final double netBalanceForCurrentUser;
  final List<GroupBalanceEntry> debts;

  const GroupBalance({
    required this.groupId,
    required this.currency,
    required this.netBalanceForCurrentUser,
    this.debts = const [],
  });

  factory GroupBalance.fromJson(Map<String, dynamic> json) {
    return GroupBalance(
      groupId: json['groupId'] as String,
      currency: json['currency'] as String? ?? 'USD',
      netBalanceForCurrentUser:
          (json['netBalanceForCurrentUser'] as num?)?.toDouble() ?? 0,
      debts: (json['debts'] as List<dynamic>?)
              ?.map((e) =>
                  GroupBalanceEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
