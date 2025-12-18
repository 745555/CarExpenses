// core/use_cases/car_use_cases.dart

import '../interfaces/repositories/car_repository.dart';
import '../entities/car.dart';

class GetCarsUseCase {
  final CarRepository repository;
  
  GetCarsUseCase(this.repository);
  
  Future<List<Car>> execute() => repository.getAllCars();
}

class AddCarUseCase {
  final CarRepository repository;
  
  AddCarUseCase(this.repository);
  
  Future<String> execute(Car car) => repository.addCar(car);
}

class DeleteCarUseCase {
  final CarRepository repository;
  
  DeleteCarUseCase(this.repository);
  
  Future<void> execute(String id) => repository.deleteCar(id);
}