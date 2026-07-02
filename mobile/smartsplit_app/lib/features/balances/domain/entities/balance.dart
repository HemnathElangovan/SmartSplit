import 'package:smartsplit_app/core/network/json_utils.dart';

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
      userId: JsonUtils.readString(json['userId']),
      totalOwedToMe: JsonUtils.readDouble(json['totalOwedToMe']),
      totalIOwe: JsonUtils.readDouble(json['totalIOwe']),
      netBalance: JsonUtils.readDouble(json['netBalance']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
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
      friendUserId: JsonUtils.readString(json['friendUserId']),
      balance: JsonUtils.readDouble(json['balance']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      direction: JsonUtils.readString(json['direction'], fallback: 'EVEN'),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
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
      debtorId: JsonUtils.readString(json['debtorId']),
      creditorId: JsonUtils.readString(json['creditorId']),
      amount: JsonUtils.readDouble(json['amount']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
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
      groupId: JsonUtils.readString(json['groupId']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      netBalanceForCurrentUser:
          JsonUtils.readDouble(json['netBalanceForCurrentUser']),
      debts: (json['debts'] as List<dynamic>?)
              ?.map((e) =>
                  GroupBalanceEntry.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
    );
  }
}
