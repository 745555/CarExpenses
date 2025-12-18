// presentation/view_models/add_expense_view_model.dart

import 'package:flutter/material.dart';
import '../../core/entities/car.dart';
import '../../core/entities/expense.dart';
import '../../core/use_cases/expense_use_cases.dart';
import '../../core/use_cases/car_use_cases.dart';

class AddExpenseViewModel with ChangeNotifier {
  final AddExpenseUseCase addExpenseUseCase;
  final GetCarsUseCase getCarsUseCase;
  
  AddExpenseViewModel({
    required this.addExpenseUseCase,
    required this.getCarsUseCase,
  });
  
  List<Car> _cars = [];
  List<Car> get cars => _cars;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _selectedCarId;
  String? get selectedCarId => _selectedCarId;
  
  ExpenseType _selectedType = ExpenseType.fuel;
  ExpenseType get selectedType => _selectedType;
  
  RecurrenceType _selectedRecurrence = RecurrenceType.none;
  RecurrenceType get selectedRecurrence => _selectedRecurrence;
  
  DateTime _selectedDate = DateTime.now();
  DateTime get selectedDate => _selectedDate;
  
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  
  Future<void> loadCars() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _cars = await getCarsUseCase.execute();
      if (_cars.isNotEmpty) {
        _selectedCarId = _cars.first.id;
      }
    } catch (error) {
      _errorMessage = 'فشل تحميل السيارات: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void setSelectedCar(String? carId) {
    _selectedCarId = carId;
    notifyListeners();
  }
  
  void setSelectedType(ExpenseType type) {
    _selectedType = type;
    notifyListeners();
  }
  
  void setSelectedRecurrence(RecurrenceType recurrence) {
    _selectedRecurrence = recurrence;
    notifyListeners();
  }
  
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }
  
  Future<bool> addExpense({
    required double amount,
    String? notes,
  }) async {
    if (_selectedCarId == null) {
      _errorMessage = 'الرجاء اختيار سيارة';
      notifyListeners();
      return false;
    }
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final expense = Expense(
        id: '',
        carId: _selectedCarId!,
        type: _selectedType,
        amount: amount,
        date: _selectedDate,
        recurrence: _selectedRecurrence,
        notes: notes,
        createdAt: DateTime.now(),
      );
      
      await addExpenseUseCase.execute(expense);
      return true;
    } catch (error) {
      _errorMessage = 'فشل إضافة المصروف: $error';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}