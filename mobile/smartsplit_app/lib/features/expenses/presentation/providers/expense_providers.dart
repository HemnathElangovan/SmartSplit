import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/expenses/data/datasources/expense_remote_datasource.dart';
import 'package:smartsplit_app/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/domain/repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl(
    ExpenseRemoteDataSource(ref.watch(dioProvider)),
  );
});

final expenseFiltersProvider =
    StateProvider<ExpenseFilters>((ref) => const ExpenseFilters());

final expensesListProvider =
    FutureProvider.autoDispose<PageResponse<Expense>>((ref) async {
  final repo = ref.watch(expenseRepositoryProvider);
  final filters = ref.watch(expenseFiltersProvider);
  return repo.listExpenses(filters);
});

final expenseDetailProvider =
    FutureProvider.autoDispose.family<Expense, String>((ref, id) async {
  final repo = ref.watch(expenseRepositoryProvider);
  return repo.getExpense(id);
});

class ExpenseController extends StateNotifier<AsyncValue<void>> {
  ExpenseController(this._repository) : super(const AsyncData(null));

  final ExpenseRepository _repository;

  Future<Expense?> createExpense(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    Expense? result;
    state = await AsyncValue.guard(() async {
      result = await _repository.createExpense(data);
    });
    return state.hasError ? null : result;
  }

  Future<Expense?> updateExpense(String id, Map<String, dynamic> data) async {
    state = const AsyncLoading();
    Expense? result;
    state = await AsyncValue.guard(() async {
      result = await _repository.updateExpense(id, data);
    });
    return state.hasError ? null : result;
  }

  Future<void> deleteExpense(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.deleteExpense(id));
  }

  Future<Expense?> duplicateExpense(String id) async {
    state = const AsyncLoading();
    Expense? result;
    state = await AsyncValue.guard(() async {
      result = await _repository.duplicateExpense(id);
    });
    return state.hasError ? null : result;
  }
}

final expenseControllerProvider =
    StateNotifierProvider<ExpenseController, AsyncValue<void>>((ref) {
  return ExpenseController(ref.watch(expenseRepositoryProvider));
});

final expenseRecentProvider =
    FutureProvider.autoDispose<PageResponse<ExpenseTimelineEntry>>((ref) async {
  final repo = ref.watch(expenseRepositoryProvider);
  return repo.getRecentExpenses();
});

final expenseTimelineProvider =
    FutureProvider.autoDispose<PageResponse<ExpenseTimelineEntry>>((ref) async {
  final repo = ref.watch(expenseRepositoryProvider);
  final filters = ref.watch(expenseFiltersProvider);
  return repo.getExpenseTimeline(filters);
});

final billCalculationProvider = FutureProvider.autoDispose
    .family<BillCalculation, Map<String, dynamic>>((ref, data) async {
  final repo = ref.watch(expenseRepositoryProvider);
  return repo.calculateBill(data);
});
