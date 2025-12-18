// infrastructure/repositories/expense_repository_impl.dart

import 'package:uuid/uuid.dart';
import '../../core/entities/expense.dart';
import '../../core/entities/statistics.dart';
import '../../core/interfaces/repositories/expense_repository.dart';
import '../database/local_database.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final LocalDatabase database;
  final Uuid _uuid = const Uuid();
  
  ExpenseRepositoryImpl(this.database);
  
  @override
  Future<List<Expense>> getExpenses({
    String? carId,
    DateTime? startDate,
    DateTime? endDate,
    ExpenseType? type,
  }) async {
    try {
      final db = database.database;
      
      String where = '1=1';
      final whereArgs = <dynamic>[];
      
      if (carId != null) {
        where += ' AND car_id = ?';
        whereArgs.add(carId);
      }
      
      if (startDate != null) {
        where += ' AND date >= ?';
        whereArgs.add(startDate.millisecondsSinceEpoch);
      }
      
      if (endDate != null) {
        where += ' AND date <= ?';
        whereArgs.add(endDate.millisecondsSinceEpoch);
      }
      
      if (type != null) {
        where += ' AND type = ?';
        whereArgs.add(type.index);
      }
      
      final maps = await db.query(
        'expenses',
        where: where,
        whereArgs: whereArgs,
        orderBy: 'date DESC',
      );
      
      return maps.map((map) => Expense(
        id: map['id'] as String,
        carId: map['car_id'] as String,
        type: ExpenseType.values[map['type'] as int],
        amount: map['amount'] as double,
        date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
        recurrence: RecurrenceType.values[map['recurrence'] as int],
        notes: map['notes'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      )).toList();
    } catch (e) {
      throw Exception('Failed to get expenses: $e');
    }
  }
  
  @override
  Future<String> addExpense(Expense expense) async {
    try {
      final db = database.database;
      final id = _uuid.v4();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      await db.insert('expenses', {
        'id': id,
        'car_id': expense.carId,
        'type': expense.type.index,
        'amount': expense.amount,
        'date': expense.date.millisecondsSinceEpoch,
        'recurrence': expense.recurrence.index,
        'notes': expense.notes,
        'created_at': now,
      });
      
      return id;
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }
  
  @override
  Future<void> updateExpense(Expense expense) async {
    try {
      final db = database.database;
      
      await db.update(
        'expenses',
        {
          'car_id': expense.carId,
          'type': expense.type.index,
          'amount': expense.amount,
          'date': expense.date.millisecondsSinceEpoch,
          'recurrence': expense.recurrence.index,
          'notes': expense.notes,
        },
        where: 'id = ?',
        whereArgs: [expense.id],
      );
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }
  
  @override
  Future<void> deleteExpense(String id) async {
    try {
      final db = database.database;
      
      await db.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }
  
  @override
  Future<ExpenseStatistics> getStatistics({
    String? carId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final expenses = await getExpenses(
        carId: carId,
        startDate: startDate,
        endDate: endDate,
      );
      
      if (expenses.isEmpty) {
        return ExpenseStatistics(
          totalAmount: 0,
          monthlyAverage: 0,
          amountByType: {},
          totalExpenses: 0,
        );
      }
      
      final totalAmount = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
      
      // حساب المتوسط الشهري
      final firstExpense = expenses.last.date;
      final lastExpense = expenses.first.date;
      final monthsDifference = _calculateMonthsDifference(firstExpense, lastExpense);
      final monthlyAverage = monthsDifference > 0 ? totalAmount / monthsDifference : totalAmount;
      
      // تجميع حسب النوع
      final amountByType = <ExpenseType, double>{};
      for (final expense in expenses) {
        amountByType.update(
          expense.type,
          (value) => value + expense.amount,
          ifAbsent: () => expense.amount,
        );
      }
      
      return ExpenseStatistics(
        totalAmount: totalAmount,
        monthlyAverage: monthlyAverage,
        amountByType: amountByType,
        totalExpenses: expenses.length,
      );
    } catch (e) {
      throw Exception('Failed to get statistics: $e');
    }
  }
  
  int _calculateMonthsDifference(DateTime start, DateTime end) {
    final months = (end.year - start.year) * 12 + (end.month - start.month);
    return months == 0 ? 1 : months;
  }
}