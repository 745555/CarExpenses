// core/use_cases/expense_use_cases.dart

import '../interfaces/repositories/expense_repository.dart';
import '../interfaces/services/notification_service.dart';
import '../entities/expense.dart';
import '../entities/statistics.dart';

class GetExpensesUseCase {
  final ExpenseRepository repository;
  
  GetExpensesUseCase(this.repository);
  
  Future<List<Expense>> execute({
    String? carId,
    DateTime? startDate,
    DateTime? endDate,
    ExpenseType? type,
  }) {
    return repository.getExpenses(
      carId: carId,
      startDate: startDate,
      endDate: endDate,
      type: type,
    );
  }
}

class AddExpenseUseCase {
  final ExpenseRepository expenseRepository;
  final NotificationService notificationService;
  
  AddExpenseUseCase({
    required this.expenseRepository,
    required this.notificationService,
  });
  
  Future<String> execute(Expense expense) async {
    final id = await expenseRepository.addExpense(expense);
    
    // إذا كان مصروف دوري، نضبط تنبيه
    if (expense.recurrence != RecurrenceType.none) {
      await notificationService.scheduleRecurringExpenseNotification(expense);
    }
    
    return id;
  }
}

class GetExpenseStatisticsUseCase {
  final ExpenseRepository repository;
  
  GetExpenseStatisticsUseCase(this.repository);
  
  Future<ExpenseStatistics> execute({
    String? carId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return repository.getStatistics(
      carId: carId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}