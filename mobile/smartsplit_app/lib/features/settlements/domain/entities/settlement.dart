import 'package:smartsplit_app/core/network/json_utils.dart';

class SettlementTransaction {
  final String id;
  final String payerId;
  final String receiverId;
  final double amount;
  final String status;
  final String? paymentMethod;
  final String? upiReference;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const SettlementTransaction({
    required this.id,
    required this.payerId,
    required this.receiverId,
    required this.amount,
    required this.status,
    this.paymentMethod,
    this.upiReference,
    this.createdAt,
    this.completedAt,
  });

  factory SettlementTransaction.fromJson(Map<String, dynamic> json) {
    return SettlementTransaction(
      id: JsonUtils.readString(json['id']),
      payerId: JsonUtils.readString(json['payerId']),
      receiverId: JsonUtils.readString(json['receiverId']),
      amount: JsonUtils.readDouble(json['amount']),
      status: JsonUtils.readString(json['status'], fallback: 'PENDING'),
      paymentMethod: JsonUtils.readNullableString(json['paymentMethod']),
      upiReference: JsonUtils.readNullableString(json['upiReference']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
      completedAt: JsonUtils.readDateTime(json['completedAt']),
    );
  }
}

class SettlementPreview {
  final String groupId;
  final String algorithm;
  final String currency;
  final double totalAmount;
  final double optimizedAmount;
  final int beforeTransactionCount;
  final int afterTransactionCount;
  final double moneySaved;
  final List<SettlementTransaction> transactions;

  const SettlementPreview({
    required this.groupId,
    required this.algorithm,
    required this.currency,
    required this.totalAmount,
    required this.optimizedAmount,
    required this.beforeTransactionCount,
    required this.afterTransactionCount,
    required this.moneySaved,
    this.transactions = const [],
  });

  factory SettlementPreview.fromJson(Map<String, dynamic> json) {
    return SettlementPreview(
      groupId: JsonUtils.readString(json['groupId']),
      algorithm: JsonUtils.readString(json['algorithm'],
          fallback: 'MINIMUM_CASH_FLOW'),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      totalAmount: JsonUtils.readDouble(json['totalAmount']),
      optimizedAmount: JsonUtils.readDouble(json['optimizedAmount']),
      beforeTransactionCount: JsonUtils.readInt(json['beforeTransactionCount']),
      afterTransactionCount: JsonUtils.readInt(json['afterTransactionCount']),
      moneySaved: JsonUtils.readDouble(json['moneySaved']),
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((e) =>
                  SettlementTransaction.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
    );
  }
}

class SettlementSummary {
  final String id;
  final String groupId;
  final String status;
  final String algorithm;
  final String currency;
  final int transactionCount;
  final double totalAmount;
  final DateTime? createdAt;

  const SettlementSummary({
    required this.id,
    required this.groupId,
    required this.status,
    required this.algorithm,
    required this.currency,
    required this.transactionCount,
    required this.totalAmount,
    this.createdAt,
  });

  factory SettlementSummary.fromJson(Map<String, dynamic> json) {
    return SettlementSummary(
      id: JsonUtils.readString(json['id']),
      groupId: JsonUtils.readString(json['groupId']),
      status: JsonUtils.readString(json['status'], fallback: 'PENDING'),
      algorithm: JsonUtils.readString(json['algorithm']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      transactionCount: JsonUtils.readInt(json['transactionCount']),
      totalAmount: JsonUtils.readDouble(json['totalAmount']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}
