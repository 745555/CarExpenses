// presentation/view_models/cars_view_model.dart

import 'package:flutter/material.dart';
import '../../core/entities/car.dart';
import '../../core/use_cases/car_use_cases.dart';

class CarsViewModel with ChangeNotifier {
  final GetCarsUseCase getCarsUseCase;
  final AddCarUseCase addCarUseCase;
  final DeleteCarUseCase deleteCarUseCase;
  
  CarsViewModel({
    required this.getCarsUseCase,
    required this.addCarUseCase,
    required this.deleteCarUseCase,
  });
  
  List<Car> _cars = [];
  List<Car> get cars => _cars;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  
  Future<void> loadCars() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _cars = await getCarsUseCase.execute();
    } catch (error) {
      _errorMessage = 'فشل تحميل السيارات: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> addCar({
    required String name,
    required String model,
    required int year,
    required String plateNumber,
  }) async {
    try {
      final car = Car(
        id: '', // سيتم توليده في الـ Repository
        name: name,
        model: model,
        year: year,
        plateNumber: plateNumber,
        createdAt: DateTime.now(),
      );
      
      await addCarUseCase.execute(car);
      await loadCars(); // إعادة تحميل القائمة
      return true;
    } catch (error) {
      _errorMessage = 'فشل إضافة السيارة: $error';
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> deleteCar(String id) async {
    try {
      await deleteCarUseCase.execute(id);
      await loadCars(); // إعادة تحميل القائمة
      return true;
    } catch (error) {
      _errorMessage = 'فشل حذف السيارة: $error';
      notifyListeners();
      return false;
    }
  }
}