// core/interfaces/repositories/car_repository.dart
import 'package:ezoo/core/entities/car.dart';

abstract class CarRepository {
  Future<List<Car>> getAllCars();
  Future<Car?> getCarById(String id);
  Future<String> addCar(Car car);
  Future<void> updateCar(Car car);
  Future<void> deleteCar(String id);
}



