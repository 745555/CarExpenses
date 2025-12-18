// presentation/view_models/dashboard_view_model.dart

// ignore_for_file: avoid_print

import 'package:ezoo/core/entities/statistics.dart';
import 'package:flutter/material.dart';
import '../../core/entities/expense.dart';
import '../../core/use_cases/car_use_cases.dart';
import '../../core/use_cases/expense_use_cases.dart';

class DashboardViewModel with ChangeNotifier {
  final GetCarsUseCase _getCarsUseCase;
  final GetExpenseStatisticsUseCase _getStatisticsUseCase;
  final GetExpensesUseCase _getExpensesUseCase;
  
  DashboardViewModel({
    required GetCarsUseCase getCarsUseCase,
    required GetExpenseStatisticsUseCase getStatisticsUseCase,
    required GetExpensesUseCase getExpensesUseCase,
  }) : 
        _getCarsUseCase = getCarsUseCase,
        _getStatisticsUseCase = getStatisticsUseCase,
        _getExpensesUseCase = getExpensesUseCase;
  
  int _carCount = 0;
  int get carCount => _carCount;
  
  double _totalExpenses = 0;
  double get totalExpenses => _totalExpenses;
  
  List<Expense> _recentExpenses = [];
  List<Expense> get recentExpenses => _recentExpenses;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  Future<void> loadDashboardData() async {
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();
    
    try {
      // تحميل البيانات بشكل متوازي
      final results = await Future.wait([
        _getCarsUseCase.execute(),
        _getStatisticsUseCase.execute(),
        _getExpensesUseCase.execute(),
      ]);
      
      _carCount = (results[0] as List).length;
      _totalExpenses = (results[1] as ExpenseStatistics).totalAmount;
      _recentExpenses = (results[2] as List<Expense>).take(5).toList();
      
    } catch (error) {
      print('Error loading dashboard: $error');
      // نحافظ على البيانات القديمة في حالة الخطأ
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void refresh() {
    loadDashboardData();
  }
}