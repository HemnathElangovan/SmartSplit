import 'package:smartsplit_app/core/network/json_utils.dart';

class Payment {
  final String id;
  final String payerId;
  final String receiverId;
  final double amount;
  final double paidAmount;
  final double remainingAmount;
  final String currency;
  final String status;
  final String paymentMethod;
  final String? groupId;
  final String? settlementId;
  final String? settlementTransactionId;
  final String? description;
  final String? referenceId;
  final String? referenceType;
  final String createdBy;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  const Payment({
    required this.id,
    required this.payerId,
    required this.receiverId,
    required this.amount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.currency,
    required this.status,
    required this.paymentMethod,
    this.groupId,
    this.settlementId,
    this.settlementTransactionId,
    this.description,
    this.referenceId,
    this.referenceType,
    required this.createdBy,
    this.expiresAt,
    this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: JsonUtils.readString(json['id']),
      payerId: JsonUtils.readString(json['payerId']),
      receiverId: JsonUtils.readString(json['receiverId']),
      amount: JsonUtils.readDouble(json['amount']),
      paidAmount: JsonUtils.readDouble(json['paidAmount']),
      remainingAmount: JsonUtils.readDouble(json['remainingAmount']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      status: JsonUtils.readString(json['status'], fallback: 'PENDING'),
      paymentMethod:
          JsonUtils.readString(json['paymentMethod'], fallback: 'MANUAL'),
      groupId: JsonUtils.readNullableString(json['groupId']),
      settlementId: JsonUtils.readNullableString(json['settlementId']),
      settlementTransactionId:
          JsonUtils.readNullableString(json['settlementTransactionId']),
      description: JsonUtils.readNullableString(json['description']),
      referenceId: JsonUtils.readNullableString(json['referenceId']),
      referenceType: JsonUtils.readNullableString(json['referenceType']),
      createdBy: JsonUtils.readString(json['createdBy']),
      expiresAt: JsonUtils.readDateTime(json['expiresAt']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
      completedAt: JsonUtils.readDateTime(json['completedAt']),
    );
  }

  bool get isPending => status == 'PENDING' || status == 'PARTIAL';
  bool get isPaid => status == 'PAID';
  bool get isCancelled => status == 'CANCELLED';
  bool get isFailed => status == 'FAILED';
}

class PaymentHistoryEntry {
  final String id;
  final String paymentId;
  final String? fromStatus;
  final String toStatus;
  final String changedBy;
  final String? note;
  final DateTime? createdAt;

  const PaymentHistoryEntry({
    required this.id,
    required this.paymentId,
    this.fromStatus,
    required this.toStatus,
    required this.changedBy,
    this.note,
    this.createdAt,
  });

  factory PaymentHistoryEntry.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryEntry(
      id: JsonUtils.readString(json['id']),
      paymentId: JsonUtils.readString(json['paymentId']),
      fromStatus: JsonUtils.readNullableString(json['fromStatus']),
      toStatus: JsonUtils.readString(json['toStatus']),
      changedBy: JsonUtils.readString(json['changedBy']),
      note: JsonUtils.readNullableString(json['note']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}

class LedgerEntry {
  final String id;
  final String eventType;
  final String? referenceId;
  final String? referenceType;
  final String? groupId;
  final String userId;
  final String? counterpartyId;
  final double? amount;
  final String currency;
  final String? description;
  final DateTime? createdAt;

  const LedgerEntry({
    required this.id,
    required this.eventType,
    this.referenceId,
    this.referenceType,
    this.groupId,
    required this.userId,
    this.counterpartyId,
    this.amount,
    required this.currency,
    this.description,
    this.createdAt,
  });

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: JsonUtils.readString(json['id']),
      eventType: JsonUtils.readString(json['eventType']),
      referenceId: JsonUtils.readNullableString(json['referenceId']),
      referenceType: JsonUtils.readNullableString(json['referenceType']),
      groupId: JsonUtils.readNullableString(json['groupId']),
      userId: JsonUtils.readString(json['userId']),
      counterpartyId: JsonUtils.readNullableString(json['counterpartyId']),
      amount: JsonUtils.readNullableDouble(json['amount']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      description: JsonUtils.readNullableString(json['description']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}

class AuditLogEntry {
  final String id;
  final String referenceId;
  final String referenceType;
  final double beforeBalance;
  final double afterBalance;
  final String performedBy;
  final String currency;
  final DateTime? createdAt;

  const AuditLogEntry({
    required this.id,
    required this.referenceId,
    required this.referenceType,
    required this.beforeBalance,
    required this.afterBalance,
    required this.performedBy,
    required this.currency,
    this.createdAt,
  });

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) {
    return AuditLogEntry(
      id: JsonUtils.readString(json['id']),
      referenceId: JsonUtils.readString(json['referenceId']),
      referenceType: JsonUtils.readString(json['referenceType']),
      beforeBalance: JsonUtils.readDouble(json['beforeBalance']),
      afterBalance: JsonUtils.readDouble(json['afterBalance']),
      performedBy: JsonUtils.readString(json['performedBy']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}

class PaymentReceipt {
  final String id;
  final String paymentId;
  final String receiptNumber;
  final String payerId;
  final String receiverId;
  final double amount;
  final String currency;
  final String paymentMethod;
  final String? settlementId;
  final DateTime? issuedAt;

  const PaymentReceipt({
    required this.id,
    required this.paymentId,
    required this.receiptNumber,
    required this.payerId,
    required this.receiverId,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    this.settlementId,
    this.issuedAt,
  });

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) {
    return PaymentReceipt(
      id: JsonUtils.readString(json['id']),
      paymentId: JsonUtils.readString(json['paymentId']),
      receiptNumber: JsonUtils.readString(json['receiptNumber']),
      payerId: JsonUtils.readString(json['payerId']),
      receiverId: JsonUtils.readString(json['receiverId']),
      amount: JsonUtils.readDouble(json['amount']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      paymentMethod:
          JsonUtils.readString(json['paymentMethod'], fallback: 'MANUAL'),
      settlementId: JsonUtils.readNullableString(json['settlementId']),
      issuedAt: JsonUtils.readDateTime(json['issuedAt']),
    );
  }
}

class PaymentDetail {
  final Payment payment;
  final List<PaymentHistoryEntry> history;
  final List<LedgerEntry> ledgerEntries;
  final List<AuditLogEntry> auditLogs;
  final PaymentReceipt? receipt;

  const PaymentDetail({
    required this.payment,
    this.history = const [],
    this.ledgerEntries = const [],
    this.auditLogs = const [],
    this.receipt,
  });

  factory PaymentDetail.fromJson(Map<String, dynamic> json) {
    return PaymentDetail(
      payment: Payment.fromJson(JsonUtils.readMap(json['payment'])),
      history: (json['history'] as List<dynamic>?)
              ?.map((e) =>
                  PaymentHistoryEntry.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
      ledgerEntries: (json['ledgerEntries'] as List<dynamic>?)
              ?.map((e) => LedgerEntry.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
      auditLogs: (json['auditLogs'] as List<dynamic>?)
              ?.map((e) => AuditLogEntry.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
      receipt: json['receipt'] != null
          ? PaymentReceipt.fromJson(JsonUtils.readMap(json['receipt']))
          : null,
    );
  }
}

class FinancialHistory {
  final List<PaymentHistoryEntry> paymentHistory;
  final List<LedgerEntry> ledgerEntries;

  const FinancialHistory({
    this.paymentHistory = const [],
    this.ledgerEntries = const [],
  });

  factory FinancialHistory.fromJson(Map<String, dynamic> json) {
    return FinancialHistory(
      paymentHistory: (json['paymentHistory'] as List<dynamic>?)
              ?.map((e) =>
                  PaymentHistoryEntry.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
      ledgerEntries: (json['ledgerEntries'] as List<dynamic>?)
              ?.map((e) => LedgerEntry.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
    );
  }
}
