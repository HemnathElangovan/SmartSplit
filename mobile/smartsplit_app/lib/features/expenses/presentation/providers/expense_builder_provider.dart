import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_builder_split_config.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';

class ExpenseBuilderState {
  const ExpenseBuilderState({
    this.group,
    this.shop,
    this.items = const [],
    this.selectedParticipants = const [],
    this.paidByUserId,
    this.title = '',
    this.category,
    this.notes,
    this.tax = 0,
    this.discount = 0,
    this.tip = 0,
    this.serviceCharge = 0,
    this.splitType = SplitType.equal,
    this.customShareAmounts = const {},
    this.participantPercentages = const {},
    this.participantWeights = const {},
    this.itemAssignments = const {},
    this.expenseDate,
    this.billCalculation,
    this.isCalculating = false,
    this.isSaving = false,
    this.error,
    this.allGroupMembers = const [],
  });

  final ExpenseGroup? group;
  final Shop? shop;
  final List<ExpenseItem> items;
  final List<GroupMember> selectedParticipants;
  final String? paidByUserId;
  final String title;
  final String? category;
  final String? notes;
  final double tax;
  final double discount;
  final double tip;
  final double serviceCharge;
  final SplitType splitType;
  final Map<String, double> customShareAmounts;
  final Map<String, double> participantPercentages;
  final Map<String, int> participantWeights;
  final Map<String, Set<String>> itemAssignments;
  final DateTime? expenseDate;
  final BillCalculation? billCalculation;
  final bool isCalculating;
  final bool isSaving;
  final String? error;
  final List<GroupMember> allGroupMembers;

  String get currency => group?.defaultCurrency ?? 'USD';

  double get itemsSubtotal =>
      items.fold(0.0, (sum, item) => sum + (item.amount * item.quantity));

  double get netTotal => expenseNetTotal(
        itemsSubtotal: itemsSubtotal,
        tax: tax,
        discount: discount,
        tip: tip,
        serviceCharge: serviceCharge,
      );

  List<GroupMember> get effectiveParticipants =>
      resolveEffectiveParticipants(selectedParticipants, allGroupMembers);

  bool get hasRequiredFields =>
      group != null &&
      shop != null &&
      items.isNotEmpty &&
      paidByUserId != null &&
      title.trim().isNotEmpty;

  bool get isSplitConfigValid => isSplitConfigValidFor(
        splitType: splitType,
        participants: effectiveParticipants,
        netTotal: netTotal,
        customShareAmounts: customShareAmounts,
        participantPercentages: participantPercentages,
        participantWeights: participantWeights,
        items: items,
        itemAssignments: itemAssignments,
      );

  bool get canCalculate =>
      hasRequiredFields && isSplitConfigValid && !isCalculating;

  bool get canSave => hasRequiredFields && isSplitConfigValid && !isSaving;

  ExpenseBuilderState copyWith({
    ExpenseGroup? group,
    Shop? shop,
    List<ExpenseItem>? items,
    List<GroupMember>? selectedParticipants,
    String? paidByUserId,
    String? title,
    String? category,
    String? notes,
    double? tax,
    double? discount,
    double? tip,
    double? serviceCharge,
    SplitType? splitType,
    Map<String, double>? customShareAmounts,
    Map<String, double>? participantPercentages,
    Map<String, int>? participantWeights,
    Map<String, Set<String>>? itemAssignments,
    DateTime? expenseDate,
    BillCalculation? billCalculation,
    bool? isCalculating,
    bool? isSaving,
    String? error,
    List<GroupMember>? allGroupMembers,
    bool clearError = false,
    bool clearBill = false,
    bool clearPaidBy = false,
  }) {
    return ExpenseBuilderState(
      group: group ?? this.group,
      shop: shop ?? this.shop,
      items: items ?? this.items,
      selectedParticipants: selectedParticipants ?? this.selectedParticipants,
      paidByUserId: clearPaidBy ? null : (paidByUserId ?? this.paidByUserId),
      title: title ?? this.title,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      tip: tip ?? this.tip,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      splitType: splitType ?? this.splitType,
      customShareAmounts: customShareAmounts ?? this.customShareAmounts,
      participantPercentages:
          participantPercentages ?? this.participantPercentages,
      participantWeights: participantWeights ?? this.participantWeights,
      itemAssignments: itemAssignments ?? this.itemAssignments,
      expenseDate: expenseDate ?? this.expenseDate,
      billCalculation: clearBill ? null : (billCalculation ?? this.billCalculation),
      isCalculating: isCalculating ?? this.isCalculating,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      allGroupMembers: allGroupMembers ?? this.allGroupMembers,
    );
  }
}

class ExpenseBuilderNotifier extends StateNotifier<ExpenseBuilderState> {
  ExpenseBuilderNotifier(this._ref)
      : super(ExpenseBuilderState(expenseDate: DateTime.now()));

  final Ref _ref;

  void setGroupMembers(List<GroupMember> members) {
    if (_sameMembers(state.allGroupMembers, members)) return;
    state = state.copyWith(
      allGroupMembers: members,
      clearBill: true,
    );
    _ensureSplitDefaults(members);
  }

  bool _sameMembers(List<GroupMember> a, List<GroupMember> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].userId != b[i].userId) return false;
    }
    return true;
  }

  void selectGroup(ExpenseGroup group) {
    state = state.copyWith(
      group: group,
      selectedParticipants: const [],
      allGroupMembers: const [],
      customShareAmounts: const {},
      participantPercentages: const {},
      participantWeights: const {},
      itemAssignments: const {},
      clearPaidBy: true,
      clearBill: true,
      clearError: true,
    );
  }

  void selectShop(Shop shop) {
    final shopChanged = state.shop?.id != shop.id;
    state = state.copyWith(
      shop: shop,
      items: shopChanged ? const [] : state.items,
      itemAssignments: shopChanged ? const {} : state.itemAssignments,
      title: state.title.isEmpty ? shop.name : state.title,
      clearBill: true,
      clearError: true,
    );
  }

  void setItems(List<ExpenseItem> items) {
    final validKeys = items.map(expenseItemAssignmentKey).toSet();
    final prunedAssignments = Map<String, Set<String>>.fromEntries(
      state.itemAssignments.entries.where(
        (entry) => validKeys.contains(entry.key),
      ),
    );
    state = state.copyWith(
      items: items,
      itemAssignments: prunedAssignments,
      clearBill: true,
      clearError: true,
    );
  }

  void toggleParticipant(GroupMember member) {
    final current = List<GroupMember>.from(state.selectedParticipants);
    final index = current.indexWhere((m) => m.userId == member.userId);
    if (index >= 0) {
      current.removeAt(index);
    } else {
      current.add(member);
    }
    state = state.copyWith(
      selectedParticipants: current,
      clearBill: true,
      clearError: true,
    );
    _ensureSplitDefaults(state.effectiveParticipants);
  }

  void setAllParticipants(List<GroupMember> members) {
    state = state.copyWith(
      selectedParticipants: members,
      clearBill: true,
      clearError: true,
    );
    _ensureSplitDefaults(state.effectiveParticipants);
  }

  void setPaidByUserId(String? userId) {
    state = state.copyWith(
      paidByUserId: userId,
      clearBill: true,
      clearError: true,
    );
  }

  void initializePaidBy(String? currentUserId, List<GroupMember> members) {
    if (state.paidByUserId != null || currentUserId == null) return;
    final currentMember = members.where((m) => m.userId == currentUserId);
    if (currentMember.isNotEmpty) {
      state = state.copyWith(paidByUserId: currentUserId);
    } else if (members.isNotEmpty) {
      state = state.copyWith(paidByUserId: members.first.userId);
    }
  }

  void updateBillFields({
    String? title,
    String? category,
    String? notes,
    double? tax,
    double? discount,
    double? tip,
    double? serviceCharge,
  }) {
    state = state.copyWith(
      title: title,
      category: category,
      notes: notes,
      tax: tax,
      discount: discount,
      tip: tip,
      serviceCharge: serviceCharge,
      clearBill: true,
      clearError: true,
    );
  }

  void setSplitType(SplitType splitType) {
    state = state.copyWith(
      splitType: splitType,
      clearBill: true,
      clearError: true,
    );
    _ensureSplitDefaults(state.effectiveParticipants);
  }

  void setCustomShareAmount(String userId, double? amount) {
    final updated = Map<String, double>.from(state.customShareAmounts);
    if (amount == null) {
      updated.remove(userId);
    } else {
      updated[userId] = amount;
    }
    state = state.copyWith(
      customShareAmounts: updated,
      clearBill: true,
      clearError: true,
    );
  }

  void setParticipantPercentage(String userId, double? percentage) {
    final updated = Map<String, double>.from(state.participantPercentages);
    if (percentage == null) {
      updated.remove(userId);
    } else {
      updated[userId] = percentage;
    }
    state = state.copyWith(
      participantPercentages: updated,
      clearBill: true,
      clearError: true,
    );
  }

  void setParticipantWeight(String userId, int? weight) {
    final weights = Map<String, int>.from(state.participantWeights);
    if (weight == null || weight <= 0) {
      weights.remove(userId);
    } else {
      weights[userId] = weight;
    }
    state = state.copyWith(
      participantWeights: weights,
      clearBill: true,
      clearError: true,
    );
  }

  void toggleItemAssignment(String itemKey, String userId) {
    final updated = Map<String, Set<String>>.from(
      state.itemAssignments.map(
        (key, value) => MapEntry(key, Set<String>.from(value)),
      ),
    );
    final current = Set<String>.from(updated[itemKey] ?? {});
    if (current.contains(userId)) {
      current.remove(userId);
    } else {
      current
        ..clear()
        ..add(userId);
    }
    if (current.isEmpty) {
      updated.remove(itemKey);
    } else {
      updated[itemKey] = current;
    }
    state = state.copyWith(
      itemAssignments: updated,
      clearBill: true,
      clearError: true,
    );
  }

  void _ensureSplitDefaults(List<GroupMember> participants) {
    if (participants.isEmpty) return;

    switch (state.splitType) {
      case SplitType.equal:
        break;
      case SplitType.custom:
        break;
      case SplitType.percentage:
        break;
      case SplitType.weighted:
        final weights = Map<String, int>.from(state.participantWeights);
        for (final member in participants) {
          weights.putIfAbsent(member.userId, () => 1);
        }
        weights.removeWhere(
          (userId, _) => !participants.any((p) => p.userId == userId),
        );
        state = state.copyWith(participantWeights: weights);
      case SplitType.itemWise:
        break;
    }
  }

  Map<String, dynamic> buildCalculatePayload() {
    if (state.paidByUserId == null) {
      throw StateError('Paid by is required');
    }

    final date = state.expenseDate ?? DateTime.now();
    final participants = buildParticipantPayload(
      splitType: state.splitType,
      participants: state.effectiveParticipants,
      customShareAmounts: state.customShareAmounts,
      participantPercentages: state.participantPercentages,
      participantWeights: state.participantWeights,
      itemAssignments: state.itemAssignments,
    );

    return {
      'groupId': state.group!.id,
      'shopId': state.shop!.id,
      'shopName': state.shop!.name,
      'paidByUserId': state.paidByUserId,
      'title': state.title.trim(),
      'amount': state.itemsSubtotal,
      'currency': state.currency,
      if (state.category != null) 'category': state.category,
      if (state.notes != null) 'notes': state.notes,
      'tax': state.tax,
      'discount': state.discount,
      'tip': state.tip,
      'serviceCharge': state.serviceCharge,
      'splitType': state.splitType.toApiValue(),
      'expenseDate': DateFormat('yyyy-MM-dd').format(date),
      'items': state.items.map((item) => item.toJson()).toList(),
      'participants': participants,
    };
  }

  Future<void> calculateBill() async {
    if (!state.canCalculate) return;

    state = state.copyWith(isCalculating: true, clearError: true);
    try {
      final repo = _ref.read(expenseRepositoryProvider);
      final result = await repo.calculateBill(buildCalculatePayload());
      state = state.copyWith(
        billCalculation: result,
        isCalculating: false,
      );
    } catch (error) {
      state = state.copyWith(isCalculating: false, error: error.toString());
    }
  }

  Future<Expense?> saveExpense() async {
    if (!state.canSave) return null;

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      if (state.billCalculation == null) {
        await calculateBill();
      }
      if (state.billCalculation == null) {
        state = state.copyWith(isSaving: false);
        return null;
      }

      final payload = buildCalculatePayload();
      final controller = _ref.read(expenseControllerProvider.notifier);
      final expense = await controller.createExpense(payload);
      state = state.copyWith(isSaving: false);

      if (expense != null) {
        _ref.invalidate(expensesListProvider);
        _ref.invalidate(expenseRecentProvider);
        _ref.invalidate(expenseTimelineProvider);
      }
      return expense;
    } catch (error) {
      state = state.copyWith(isSaving: false, error: error.toString());
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = ExpenseBuilderState(expenseDate: DateTime.now());
  }
}

final expenseBuilderProvider =
    StateNotifierProvider.autoDispose<ExpenseBuilderNotifier, ExpenseBuilderState>(
  (ref) => ExpenseBuilderNotifier(ref),
);

List<GroupMember> effectiveParticipants(
  ExpenseBuilderState state,
  List<GroupMember> allMembers,
) =>
    state.effectiveParticipants.isNotEmpty
        ? state.effectiveParticipants
        : resolveEffectiveParticipants(state.selectedParticipants, allMembers);

bool isSplitConfigValidFor({
  required SplitType splitType,
  required List<GroupMember> participants,
  required double netTotal,
  required Map<String, double> customShareAmounts,
  required Map<String, double> participantPercentages,
  required Map<String, int> participantWeights,
  required List<ExpenseItem> items,
  required Map<String, Set<String>> itemAssignments,
}) =>
    isSplitConfigValid(
      splitType: splitType,
      participants: participants,
      netTotal: netTotal,
      customShareAmounts: customShareAmounts,
      participantPercentages: participantPercentages,
      participantWeights: participantWeights,
      items: items,
      itemAssignments: itemAssignments,
    );
