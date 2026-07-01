import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';

enum ExpenseBuilderStep {
  selectGroup,
  selectShop,
  selectItems,
  selectParticipants,
  generateBill,
  chooseSplitType,
  saveExpense,
}

class ExpenseBuilderState {
  const ExpenseBuilderState({
    this.currentStep = ExpenseBuilderStep.selectGroup,
    this.group,
    this.shop,
    this.items = const [],
    this.selectedParticipants = const [],
    this.title = '',
    this.category,
    this.notes,
    this.tax = 0,
    this.discount = 0,
    this.tip = 0,
    this.serviceCharge = 0,
    this.splitType = SplitType.equal,
    this.expenseDate,
    this.billCalculation,
    this.isCalculating = false,
    this.isSaving = false,
    this.error,
  });

  final ExpenseBuilderStep currentStep;
  final ExpenseGroup? group;
  final Shop? shop;
  final List<ExpenseItem> items;
  final List<GroupMember> selectedParticipants;
  final String title;
  final String? category;
  final String? notes;
  final double tax;
  final double discount;
  final double tip;
  final double serviceCharge;
  final SplitType splitType;
  final DateTime? expenseDate;
  final BillCalculation? billCalculation;
  final bool isCalculating;
  final bool isSaving;
  final String? error;

  static const stepLabels = [
    'Group',
    'Shop',
    'Items',
    'People',
    'Bill',
    'Split',
    'Save',
  ];

  int get stepIndex => currentStep.index;
  int get totalSteps => ExpenseBuilderStep.values.length;
  double get progress => (stepIndex + 1) / totalSteps;

  String get currency => group?.defaultCurrency ?? 'USD';

  double get itemsSubtotal =>
      items.fold(0.0, (sum, item) => sum + (item.amount * item.quantity));

  bool get canProceed {
    switch (currentStep) {
      case ExpenseBuilderStep.selectGroup:
        return group != null;
      case ExpenseBuilderStep.selectShop:
        return shop != null;
      case ExpenseBuilderStep.selectItems:
        return items.isNotEmpty;
      case ExpenseBuilderStep.selectParticipants:
        return selectedParticipants.isNotEmpty;
      case ExpenseBuilderStep.generateBill:
        return title.trim().isNotEmpty;
      case ExpenseBuilderStep.chooseSplitType:
        return billCalculation != null;
      case ExpenseBuilderStep.saveExpense:
        return billCalculation != null && !isSaving;
    }
  }

  ExpenseBuilderState copyWith({
    ExpenseBuilderStep? currentStep,
    ExpenseGroup? group,
    Shop? shop,
    List<ExpenseItem>? items,
    List<GroupMember>? selectedParticipants,
    String? title,
    String? category,
    String? notes,
    double? tax,
    double? discount,
    double? tip,
    double? serviceCharge,
    SplitType? splitType,
    DateTime? expenseDate,
    BillCalculation? billCalculation,
    bool? isCalculating,
    bool? isSaving,
    String? error,
    bool clearError = false,
    bool clearBill = false,
  }) {
    return ExpenseBuilderState(
      currentStep: currentStep ?? this.currentStep,
      group: group ?? this.group,
      shop: shop ?? this.shop,
      items: items ?? this.items,
      selectedParticipants: selectedParticipants ?? this.selectedParticipants,
      title: title ?? this.title,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      tip: tip ?? this.tip,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      splitType: splitType ?? this.splitType,
      expenseDate: expenseDate ?? this.expenseDate,
      billCalculation: clearBill ? null : (billCalculation ?? this.billCalculation),
      isCalculating: isCalculating ?? this.isCalculating,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ExpenseBuilderNotifier extends StateNotifier<ExpenseBuilderState> {
  ExpenseBuilderNotifier(this._ref)
      : super(ExpenseBuilderState(expenseDate: DateTime.now()));

  final Ref _ref;

  void selectGroup(ExpenseGroup group) {
    state = state.copyWith(
      group: group,
      clearBill: true,
      clearError: true,
    );
  }

  void selectShop(Shop shop) {
    state = state.copyWith(
      shop: shop,
      title: state.title.isEmpty ? shop.name : state.title,
      clearBill: true,
      clearError: true,
    );
  }

  void setItems(List<ExpenseItem> items) {
    state = state.copyWith(items: items, clearBill: true, clearError: true);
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
  }

  void setAllParticipants(List<GroupMember> members) {
    state = state.copyWith(
      selectedParticipants: members,
      clearBill: true,
      clearError: true,
    );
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
  }

  void nextStep() {
    if (!state.canProceed) return;
    final next = ExpenseBuilderStep.values[state.stepIndex + 1];
    state = state.copyWith(currentStep: next, clearError: true);
  }

  void previousStep() {
    if (state.stepIndex == 0) return;
    final prev = ExpenseBuilderStep.values[state.stepIndex - 1];
    state = state.copyWith(currentStep: prev, clearError: true);
  }

  void goToStep(ExpenseBuilderStep step) {
    state = state.copyWith(currentStep: step, clearError: true);
  }

  Map<String, dynamic> _buildCalculatePayload(String paidByUserId) {
    final date = state.expenseDate ?? DateTime.now();
    return {
      'groupId': state.group!.id,
      'shopId': state.shop!.id,
      'shopName': state.shop!.name,
      'paidByUserId': paidByUserId,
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
      'items': state.items.map((i) => i.toJson()).toList(),
      'participants': state.selectedParticipants
          .map((m) => {'userId': m.userId})
          .toList(),
    };
  }

  Future<void> calculateBill(String paidByUserId) async {
    if (state.group == null || state.shop == null) return;
    state = state.copyWith(isCalculating: true, clearError: true);
    try {
      final repo = _ref.read(expenseRepositoryProvider);
      final result =
          await repo.calculateBill(_buildCalculatePayload(paidByUserId));
      state = state.copyWith(
        billCalculation: result,
        isCalculating: false,
      );
    } catch (e) {
      state = state.copyWith(isCalculating: false, error: e.toString());
    }
  }

  Future<Expense?> saveExpense(String paidByUserId) async {
    if (state.group == null || state.shop == null) return null;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      if (state.billCalculation == null) {
        await calculateBill(paidByUserId);
      }
      final payload = _buildCalculatePayload(paidByUserId);
      final controller = _ref.read(expenseControllerProvider.notifier);
      final expense = await controller.createExpense(payload);
      state = state.copyWith(isSaving: false);
      if (expense != null) {
        _ref.invalidate(expensesListProvider);
        _ref.invalidate(expenseRecentProvider);
        _ref.invalidate(expenseTimelineProvider);
      }
      return expense;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }

  void reset() {
    state = ExpenseBuilderState(expenseDate: DateTime.now());
  }
}

final expenseBuilderProvider =
    StateNotifierProvider.autoDispose<ExpenseBuilderNotifier, ExpenseBuilderState>(
  (ref) => ExpenseBuilderNotifier(ref),
);
