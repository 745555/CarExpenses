import 'package:ezoo/core/entities/expense.dart';
import 'package:ezoo/core/entities/statistics.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getExpenses({
    String? carId,
    DateTime? startDate,
    DateTime? endDate,
    ExpenseType? type,
  });
  
  Future<String> addExpense(Expense expense);
  Future<void> updateExpense(Expense expense);
  Future<void> deleteExpense(String id);
  Future<ExpenseStatistics> getStatistics({
    String? carId,
    DateTime? startDate,
    DateTime? endDate,
  });
}