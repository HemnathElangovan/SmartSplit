import 'package:smartsplit_app/core/network/json_utils.dart';

enum SplitType {
  equal,
  custom,
  percentage,
  weighted,
  itemWise;

  static SplitType fromString(String value) {
    switch (value.toUpperCase()) {
      case 'CUSTOM':
        return SplitType.custom;
      case 'PERCENTAGE':
        return SplitType.percentage;
      case 'WEIGHTED':
        return SplitType.weighted;
      case 'ITEM_WISE':
        return SplitType.itemWise;
      default:
        return SplitType.equal;
    }
  }

  String toApiValue() {
    switch (this) {
      case SplitType.equal:
        return 'EQUAL';
      case SplitType.custom:
        return 'CUSTOM';
      case SplitType.percentage:
        return 'PERCENTAGE';
      case SplitType.weighted:
        return 'WEIGHTED';
      case SplitType.itemWise:
        return 'ITEM_WISE';
    }
  }

  String get displayLabel {
    switch (this) {
      case SplitType.equal:
        return 'Split Equally';
      case SplitType.custom:
        return 'Custom Amounts';
      case SplitType.percentage:
        return 'By Percentage';
      case SplitType.weighted:
        return 'By Weight';
      case SplitType.itemWise:
        return 'By Item';
    }
  }

  String get description {
    switch (this) {
      case SplitType.equal:
        return 'Everyone pays the same share';
      case SplitType.custom:
        return 'Set a custom amount per person';
      case SplitType.percentage:
        return 'Split using percentage shares';
      case SplitType.weighted:
        return 'Split using weight factors';
      case SplitType.itemWise:
        return 'Assign specific items to people';
    }
  }
}

class Expense {
  final String id;
  final String groupId;
  final String? shopId;
  final String? shopName;
  final String paidByUserId;
  final String? createdByUserId;
  final String title;
  final double amount;
  final double? subtotal;
  final double? netAmount;
  final double? grandTotal;
  final String currency;
  final String? category;
  final String? notes;
  final double? tax;
  final double? discount;
  final double? tip;
  final double? serviceCharge;
  final SplitType splitType;
  final DateTime? expenseDate;
  final List<ExpenseItem> items;
  final List<ExpenseParticipant> participants;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Expense({
    required this.id,
    required this.groupId,
    this.shopId,
    this.shopName,
    required this.paidByUserId,
    this.createdByUserId,
    required this.title,
    required this.amount,
    this.subtotal,
    this.netAmount,
    this.grandTotal,
    required this.currency,
    this.category,
    this.notes,
    this.tax,
    this.discount,
    this.tip,
    this.serviceCharge,
    this.splitType = SplitType.equal,
    this.expenseDate,
    this.items = const [],
    this.participants = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: JsonUtils.readString(json['id']),
      groupId: JsonUtils.readString(json['groupId']),
      shopId: JsonUtils.readNullableString(json['shopId']),
      shopName: JsonUtils.readNullableString(json['shopName']),
      paidByUserId: JsonUtils.readString(json['paidByUserId']),
      createdByUserId: JsonUtils.readNullableString(json['createdByUserId']),
      title: JsonUtils.readString(json['title']),
      amount: JsonUtils.readDouble(json['amount']),
      subtotal: JsonUtils.readNullableDouble(json['subtotal']),
      netAmount: JsonUtils.readNullableDouble(json['netAmount']),
      grandTotal: JsonUtils.readNullableDouble(json['grandTotal']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      category: JsonUtils.readNullableString(json['category']),
      notes: JsonUtils.readNullableString(json['notes']),
      tax: JsonUtils.readNullableDouble(json['tax']),
      discount: JsonUtils.readNullableDouble(json['discount']),
      tip: JsonUtils.readNullableDouble(json['tip']),
      serviceCharge: JsonUtils.readNullableDouble(json['serviceCharge']),
      splitType: SplitType.fromString(
          JsonUtils.readString(json['splitType'], fallback: 'EQUAL')),
      expenseDate: JsonUtils.readDateTime(json['expenseDate']),
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => ExpenseItem.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
      participants: (json['participants'] as List<dynamic>?)
              ?.map((e) =>
                  ExpenseParticipant.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
      createdAt: JsonUtils.readDateTime(json['createdAt']),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
    );
  }
}

class ExpenseItem {
  final String id;
  final String name;
  final String? menuItemId;
  final double amount;
  final int quantity;
  final double? lineTotal;

  const ExpenseItem({
    required this.id,
    required this.name,
    this.menuItemId,
    required this.amount,
    this.quantity = 1,
    this.lineTotal,
  });

  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      id: JsonUtils.readString(json['id']),
      name: JsonUtils.readString(json['name']),
      menuItemId: JsonUtils.readNullableString(json['menuItemId']),
      amount: JsonUtils.readDouble(json['amount']),
      quantity: JsonUtils.readInt(json['quantity'], fallback: 1),
      lineTotal: JsonUtils.readNullableDouble(json['lineTotal']),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        if (menuItemId != null) 'menuItemId': menuItemId,
        'amount': amount,
        'quantity': quantity,
      };

  ExpenseItem copyWith({
    String? id,
    String? name,
    String? menuItemId,
    double? amount,
    int? quantity,
    double? lineTotal,
  }) {
    return ExpenseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      menuItemId: menuItemId ?? this.menuItemId,
      amount: amount ?? this.amount,
      quantity: quantity ?? this.quantity,
      lineTotal: lineTotal ?? this.lineTotal,
    );
  }
}

class ExpenseParticipant {
  final String id;
  final String userId;
  final double? shareAmount;
  final int? weight;
  final double? percentage;

  const ExpenseParticipant({
    required this.id,
    required this.userId,
    this.shareAmount,
    this.weight,
    this.percentage,
  });

  factory ExpenseParticipant.fromJson(Map<String, dynamic> json) {
    return ExpenseParticipant(
      id: JsonUtils.readString(json['id']),
      userId: JsonUtils.readString(json['userId']),
      shareAmount: JsonUtils.readNullableDouble(json['shareAmount']),
      weight: json['weight'] != null ? JsonUtils.readInt(json['weight']) : null,
      percentage: JsonUtils.readNullableDouble(json['percentage']),
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        if (shareAmount != null) 'shareAmount': shareAmount,
        if (weight != null) 'weight': weight,
        if (percentage != null) 'percentage': percentage,
      };
}

class ExpenseFilters {
  final String? groupId;
  final String? shopId;
  final String? category;
  final DateTime? from;
  final DateTime? to;
  final String? search;

  const ExpenseFilters({
    this.groupId,
    this.shopId,
    this.category,
    this.from,
    this.to,
    this.search,
  });

  ExpenseFilters copyWith({
    String? groupId,
    String? shopId,
    String? category,
    DateTime? from,
    DateTime? to,
    String? search,
  }) {
    return ExpenseFilters(
      groupId: groupId ?? this.groupId,
      shopId: shopId ?? this.shopId,
      category: category ?? this.category,
      from: from ?? this.from,
      to: to ?? this.to,
      search: search ?? this.search,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseFilters &&
          groupId == other.groupId &&
          shopId == other.shopId &&
          category == other.category &&
          from == other.from &&
          to == other.to &&
          search == other.search;

  @override
  int get hashCode =>
      Object.hash(groupId, shopId, category, from, to, search);
}

class BillCalculation {
  final double subtotal;
  final double tax;
  final double discount;
  final double serviceCharge;
  final double tip;
  final double grandTotal;
  final String currency;
  final SplitType splitType;
  final List<ParticipantShare> participantShares;

  const BillCalculation({
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.serviceCharge,
    required this.tip,
    required this.grandTotal,
    required this.currency,
    required this.splitType,
    this.participantShares = const [],
  });

  factory BillCalculation.fromJson(Map<String, dynamic> json) {
    return BillCalculation(
      subtotal: JsonUtils.readDouble(json['subtotal']),
      tax: JsonUtils.readDouble(json['tax']),
      discount: JsonUtils.readDouble(json['discount']),
      serviceCharge: JsonUtils.readDouble(json['serviceCharge']),
      tip: JsonUtils.readDouble(json['tip']),
      grandTotal: JsonUtils.readDouble(json['grandTotal']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      splitType: SplitType.fromString(
          JsonUtils.readString(json['splitType'], fallback: 'EQUAL')),
      participantShares: (json['participantShares'] as List<dynamic>?)
              ?.map((e) =>
                  ParticipantShare.fromJson(JsonUtils.readMap(e)))
              .toList() ??
          [],
    );
  }
}

class ParticipantShare {
  final String userId;
  final double shareAmount;
  final int? weight;
  final double? percentage;
  final List<String> assignedItemIds;

  const ParticipantShare({
    required this.userId,
    required this.shareAmount,
    this.weight,
    this.percentage,
    this.assignedItemIds = const [],
  });

  factory ParticipantShare.fromJson(Map<String, dynamic> json) {
    return ParticipantShare(
      userId: JsonUtils.readString(json['userId']),
      shareAmount: JsonUtils.readDouble(json['shareAmount']),
      weight: json['weight'] != null ? JsonUtils.readInt(json['weight']) : null,
      percentage: JsonUtils.readNullableDouble(json['percentage']),
      assignedItemIds: JsonUtils.readStringList(json['assignedItemIds']),
    );
  }
}

class ExpenseTimelineEntry {
  final String id;
  final String groupId;
  final String? shopId;
  final String? shopName;
  final String title;
  final double grandTotal;
  final String currency;
  final String paidByUserId;
  final SplitType splitType;
  final DateTime? expenseDate;
  final int participantCount;
  final bool hasReceipt;
  final DateTime? createdAt;

  const ExpenseTimelineEntry({
    required this.id,
    required this.groupId,
    this.shopId,
    this.shopName,
    required this.title,
    required this.grandTotal,
    required this.currency,
    required this.paidByUserId,
    this.splitType = SplitType.equal,
    this.expenseDate,
    this.participantCount = 0,
    this.hasReceipt = false,
    this.createdAt,
  });

  factory ExpenseTimelineEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseTimelineEntry(
      id: JsonUtils.readString(json['id']),
      groupId: JsonUtils.readString(json['groupId']),
      shopId: JsonUtils.readNullableString(json['shopId']),
      shopName: JsonUtils.readNullableString(json['shopName']),
      title: JsonUtils.readString(json['title']),
      grandTotal: JsonUtils.readDouble(json['grandTotal']),
      currency: JsonUtils.readString(json['currency'], fallback: 'USD'),
      paidByUserId: JsonUtils.readString(json['paidByUserId']),
      splitType: SplitType.fromString(
          JsonUtils.readString(json['splitType'], fallback: 'EQUAL')),
      expenseDate: JsonUtils.readDateTime(json['expenseDate']),
      participantCount: JsonUtils.readInt(json['participantCount']),
      hasReceipt: JsonUtils.readBool(json['hasReceipt']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}
