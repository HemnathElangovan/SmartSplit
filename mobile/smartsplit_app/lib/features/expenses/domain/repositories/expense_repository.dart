import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';

abstract class ExpenseRepository {
  Future<PageResponse<Expense>> listExpenses(
    ExpenseFilters filters, {
    int page = 0,
    int size = 20,
  });
  Future<Expense> getExpense(String id);
  Future<Expense> createExpense(Map<String, dynamic> data);
  Future<Expense> updateExpense(String id, Map<String, dynamic> data);
  Future<void> deleteExpense(String id);
  Future<Expense> duplicateExpense(String id);
  Future<BillCalculation> calculateBill(Map<String, dynamic> data);
  Future<PageResponse<ExpenseTimelineEntry>> getRecentExpenses({
    int page = 0,
    int size = 20,
  });
  Future<PageResponse<ExpenseTimelineEntry>> getExpenseTimeline(
    ExpenseFilters filters, {
    int page = 0,
    int size = 20,
  });
}
