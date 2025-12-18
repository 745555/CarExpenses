import 'package:ezoo/core/entities/expense.dart';

class ExpenseStatistics {
  final double totalAmount;
  final double monthlyAverage;
  final Map<ExpenseType, double> amountByType;
  final int totalExpenses;
  
  ExpenseStatistics({
    required this.totalAmount,
    required this.monthlyAverage,
    required this.amountByType,
    required this.totalExpenses,
  });
}