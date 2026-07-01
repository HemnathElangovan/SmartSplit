import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/expenses/data/datasources/expense_remote_datasource.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._remote);

  final ExpenseRemoteDataSource _remote;

  @override
  Future<PageResponse<Expense>> listExpenses(
    ExpenseFilters filters, {
    int page = 0,
    int size = 20,
  }) =>
      _remote.listExpenses(filters, page: page, size: size);

  @override
  Future<Expense> getExpense(String id) => _remote.getExpense(id);

  @override
  Future<Expense> createExpense(Map<String, dynamic> data) =>
      _remote.createExpense(data);

  @override
  Future<Expense> updateExpense(String id, Map<String, dynamic> data) =>
      _remote.updateExpense(id, data);

  @override
  Future<void> deleteExpense(String id) => _remote.deleteExpense(id);

  @override
  Future<Expense> duplicateExpense(String id) => _remote.duplicateExpense(id);

  @override
  Future<BillCalculation> calculateBill(Map<String, dynamic> data) =>
      _remote.calculateBill(data);

  @override
  Future<PageResponse<ExpenseTimelineEntry>> getRecentExpenses({
    int page = 0,
    int size = 20,
  }) =>
      _remote.getRecentExpenses(page: page, size: size);

  @override
  Future<PageResponse<ExpenseTimelineEntry>> getExpenseTimeline(
    ExpenseFilters filters, {
    int page = 0,
    int size = 20,
  }) =>
      _remote.getExpenseTimeline(filters, page: page, size: size);
}
