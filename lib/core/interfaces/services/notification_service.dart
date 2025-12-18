// core/interfaces/services/notification_service.dart
import 'package:ezoo/core/entities/expense.dart';

abstract class NotificationService {
  Future<void> scheduleRecurringExpenseNotification(Expense expense);
  Future<void> cancelNotification(String expenseId);
}