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
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      shopId: json['shopId'] as String?,
      shopName: json['shopName'] as String?,
      paidByUserId: json['paidByUserId'] as String,
      createdByUserId: json['createdByUserId'] as String?,
      title: json['title'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      netAmount: (json['netAmount'] as num?)?.toDouble(),
      grandTotal: (json['grandTotal'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      category: json['category'] as String?,
      notes: json['notes'] as String?,
      tax: (json['tax'] as num?)?.toDouble(),
      discount: (json['discount'] as num?)?.toDouble(),
      tip: (json['tip'] as num?)?.toDouble(),
      serviceCharge: (json['serviceCharge'] as num?)?.toDouble(),
      splitType: SplitType.fromString(json['splitType'] as String? ?? 'EQUAL'),
      expenseDate: json['expenseDate'] != null
          ? DateTime.parse(json['expenseDate'] as String)
          : null,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => ExpenseItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      participants: (json['participants'] as List<dynamic>?)
              ?.map((e) =>
                  ExpenseParticipant.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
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
      id: json['id'] as String? ?? '',
      name: json['name'] as String,
      menuItemId: json['menuItemId'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      lineTotal: (json['lineTotal'] as num?)?.toDouble(),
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
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String,
      shareAmount: (json['shareAmount'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toInt(),
      percentage: (json['percentage'] as num?)?.toDouble(),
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
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      serviceCharge: (json['serviceCharge'] as num?)?.toDouble() ?? 0,
      tip: (json['tip'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      splitType: SplitType.fromString(json['splitType'] as String? ?? 'EQUAL'),
      participantShares: (json['participantShares'] as List<dynamic>?)
              ?.map((e) =>
                  ParticipantShare.fromJson(e as Map<String, dynamic>))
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
      userId: json['userId'] as String,
      shareAmount: (json['shareAmount'] as num?)?.toDouble() ?? 0,
      weight: (json['weight'] as num?)?.toInt(),
      percentage: (json['percentage'] as num?)?.toDouble(),
      assignedItemIds: (json['assignedItemIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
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
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      shopId: json['shopId'] as String?,
      shopName: json['shopName'] as String?,
      title: json['title'] as String,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      paidByUserId: json['paidByUserId'] as String,
      splitType: SplitType.fromString(json['splitType'] as String? ?? 'EQUAL'),
      expenseDate: json['expenseDate'] != null
          ? DateTime.parse(json['expenseDate'] as String)
          : null,
      participantCount: (json['participantCount'] as num?)?.toInt() ?? 0,
      hasReceipt: json['hasReceipt'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }
}
