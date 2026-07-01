import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';

class ExpenseRemoteDataSource {
  ExpenseRemoteDataSource(this._dio);

  final Dio _dio;
  static final _dateFormat = DateFormat('yyyy-MM-dd');

  Future<PageResponse<Expense>> listExpenses(
    ExpenseFilters filters, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/expenses',
      queryParameters: {
        'page': page,
        'size': size,
        if (filters.groupId != null) 'groupId': filters.groupId,
        if (filters.shopId != null) 'shopId': filters.shopId,
        if (filters.category != null) 'category': filters.category,
        if (filters.from != null) 'from': _dateFormat.format(filters.from!),
        if (filters.to != null) 'to': _dateFormat.format(filters.to!),
        if (filters.search != null && filters.search!.isNotEmpty)
          'search': filters.search,
      },
    );
    return parsePageData(response.data, Expense.fromJson);
  }

  Future<Expense> getExpense(String id) async {
    final response = await _dio.get('/api/v1/expenses/$id');
    return parseData(response.data, Expense.fromJson);
  }

  Future<Expense> createExpense(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/v1/expenses', data: data);
    return parseData(response.data, Expense.fromJson);
  }

  Future<Expense> updateExpense(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/api/v1/expenses/$id', data: data);
    return parseData(response.data, Expense.fromJson);
  }

  Future<void> deleteExpense(String id) async {
    final response = await _dio.delete('/api/v1/expenses/$id');
    parseVoidData(response.data);
  }

  Future<Expense> duplicateExpense(String id) async {
    final response = await _dio.post('/api/v1/expenses/$id/duplicate');
    return parseData(response.data, Expense.fromJson);
  }

  Future<BillCalculation> calculateBill(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/v1/expenses/calculate', data: data);
    return parseData(response.data, BillCalculation.fromJson);
  }

  Future<PageResponse<ExpenseTimelineEntry>> getRecentExpenses({
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/expenses/recent',
      queryParameters: {'page': page, 'size': size},
    );
    return parsePageData(response.data, ExpenseTimelineEntry.fromJson);
  }

  Future<PageResponse<ExpenseTimelineEntry>> getExpenseTimeline(
    ExpenseFilters filters, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/expenses/timeline',
      queryParameters: {
        'page': page,
        'size': size,
        if (filters.groupId != null) 'groupId': filters.groupId,
        if (filters.shopId != null) 'shopId': filters.shopId,
        if (filters.category != null) 'category': filters.category,
        if (filters.from != null) 'from': _dateFormat.format(filters.from!),
        if (filters.to != null) 'to': _dateFormat.format(filters.to!),
        if (filters.search != null && filters.search!.isNotEmpty)
          'search': filters.search,
      },
    );
    return parsePageData(response.data, ExpenseTimelineEntry.fromJson);
  }
}
