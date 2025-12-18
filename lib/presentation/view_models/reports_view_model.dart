// presentation/view_models/reports_view_model.dart

import 'package:flutter/material.dart';
import '../../core/entities/car.dart';
import '../../core/entities/expense.dart';
import '../../core/entities/statistics.dart';
import '../../core/use_cases/expense_use_cases.dart';
import '../../core/use_cases/car_use_cases.dart';

enum ReportPeriod {
  thisMonth,
  lastMonth,
  thisYear,
  lastYear,
  allTime,
  custom,
}

class ReportsViewModel with ChangeNotifier {
  final GetExpensesUseCase getExpensesUseCase;
  final GetExpenseStatisticsUseCase getStatisticsUseCase;
  final GetCarsUseCase getCarsUseCase;
  
  ReportsViewModel({
    required this.getExpensesUseCase,
    required this.getStatisticsUseCase,
    required this.getCarsUseCase,
  });
  
  List<Car> _cars = [];
  List<Car> get cars => _cars;
  
  List<Expense> _expenses = [];
  List<Expense> get expenses => _expenses;
  
  ExpenseStatistics? _statistics;
  ExpenseStatistics? get statistics => _statistics;
  
  String? _selectedCarId;
  String? get selectedCarId => _selectedCarId;
  
  ReportPeriod _selectedPeriod = ReportPeriod.thisMonth;
  ReportPeriod get selectedPeriod => _selectedPeriod;
  
  DateTime? _customStartDate;
  DateTime? _customEndDate;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  
  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      // تحميل السيارات
      _cars = await getCarsUseCase.execute();
      
      // حساب التواريخ بناءً على الفترة المحددة
      final dates = _calculateDatesForPeriod();
      
      // تحميل المصروفات
      _expenses = await getExpensesUseCase.execute(
        carId: _selectedCarId,
        startDate: dates['start'],
        endDate: dates['end'],
      );
      
      // تحميل الإحصائيات
      _statistics = await getStatisticsUseCase.execute(
        carId: _selectedCarId,
        startDate: dates['start'],
        endDate: dates['end'],
      );
    } catch (error) {
      _errorMessage = 'فشل تحميل البيانات: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void setSelectedCar(String? carId) {
    _selectedCarId = carId;
    notifyListeners();
  }
  
  void setSelectedPeriod(ReportPeriod period) {
    _selectedPeriod = period;
    notifyListeners();
  }
  
  void setCustomDates(DateTime start, DateTime end) {
    _customStartDate = start;
    _customEndDate = end;
    _selectedPeriod = ReportPeriod.custom;
    notifyListeners();
  }
  
  Map<String, DateTime?> _calculateDatesForPeriod() {
    final now = DateTime.now();
    DateTime? startDate;
    DateTime? endDate;
    
    switch (_selectedPeriod) {
      case ReportPeriod.thisMonth:
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0);
        break;
      case ReportPeriod.lastMonth:
        final lastMonth = now.month == 1 ? 12 : now.month - 1;
        final lastMonthYear = now.month == 1 ? now.year - 1 : now.year;
        startDate = DateTime(lastMonthYear, lastMonth, 1);
        endDate = DateTime(lastMonthYear, lastMonth + 1, 0);
        break;
      case ReportPeriod.thisYear:
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31);
        break;
      case ReportPeriod.lastYear:
        startDate = DateTime(now.year - 1, 1, 1);
        endDate = DateTime(now.year - 1, 12, 31);
        break;
      case ReportPeriod.allTime:
        startDate = null;
        endDate = null;
        break;
      case ReportPeriod.custom:
        startDate = _customStartDate;
        endDate = _customEndDate;
        break;
    }
    
    return {'start': startDate, 'end': endDate};
  }
}