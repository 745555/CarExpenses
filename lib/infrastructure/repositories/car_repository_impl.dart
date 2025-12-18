// infrastructure/repositories/car_repository_impl.dart

import 'package:uuid/uuid.dart';
import '../../core/entities/car.dart';
import '../../core/interfaces/repositories/car_repository.dart';
import '../database/local_database.dart';

class CarRepositoryImpl implements CarRepository {
  final LocalDatabase database;
  final Uuid _uuid = const Uuid();
  
  CarRepositoryImpl(this.database);
  
  @override
  Future<List<Car>> getAllCars() async {
    try {
      final db = database.database;
      final maps = await db.query('cars', orderBy: 'created_at DESC');
      
      return maps.map((map) => Car(
        id: map['id'] as String,
        name: map['name'] as String,
        model: map['model'] as String,
        year: map['year'] as int,
        plateNumber: map['plate_number'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      )).toList();
    } catch (e) {
      throw Exception('Failed to get cars: $e');
    }
  }
  
  @override
  Future<Car?> getCarById(String id) async {
    try {
      final db = database.database;
      final maps = await db.query(
        'cars',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      
      if (maps.isEmpty) return null;
      
      final map = maps.first;
      return Car(
        id: map['id'] as String,
        name: map['name'] as String,
        model: map['model'] as String,
        year: map['year'] as int,
        plateNumber: map['plate_number'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );
    } catch (e) {
      throw Exception('Failed to get car by id: $e');
    }
  }
  
  @override
  Future<String> addCar(Car car) async {
    try {
      final db = database.database;
      final id = _uuid.v4();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      await db.insert('cars', {
        'id': id,
        'name': car.name,
        'model': car.model,
        'year': car.year,
        'plate_number': car.plateNumber,
        'created_at': now,
      });
      
      return id;
    } catch (e) {
      throw Exception('Failed to add car: $e');
    }
  }
  
  @override
  Future<void> updateCar(Car car) async {
    try {
      final db = database.database;
      
      await db.update(
        'cars',
        {
          'name': car.name,
          'model': car.model,
          'year': car.year,
          'plate_number': car.plateNumber,
        },
        where: 'id = ?',
        whereArgs: [car.id],
      );
    } catch (e) {
      throw Exception('Failed to update car: $e');
    }
  }
  
  @override
  Future<void> deleteCar(String id) async {
    try {
      final db = database.database;
      
      // حذف جميع مصروفات السيارة أولاً بسبب ON DELETE CASCADE
      await db.delete(
        'expenses',
        where: 'car_id = ?',
        whereArgs: [id],
      );
      
      await db.delete(
        'cars',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete car: $e');
    }
  }
}