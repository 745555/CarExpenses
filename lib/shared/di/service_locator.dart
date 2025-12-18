// shared/di/service_locator.dart

// ignore_for_file: avoid_print

import 'package:get_it/get_it.dart';

// Database
import '../../infrastructure/database/local_database.dart';

// Repositories
import '../../infrastructure/repositories/car_repository_impl.dart';
import '../../infrastructure/repositories/expense_repository_impl.dart';

// Interfaces
import '../../core/interfaces/repositories/car_repository.dart';
import '../../core/interfaces/repositories/expense_repository.dart';
import '../../core/interfaces/services/notification_service.dart';

// Entities
import '../../core/entities/expense.dart';

// Use Cases
import '../../core/use_cases/car_use_cases.dart';
import '../../core/use_cases/expense_use_cases.dart';

// View Models
import '../../presentation/view_models/dashboard_view_model.dart';
import '../../presentation/view_models/cars_view_model.dart';
import '../../presentation/view_models/add_expense_view_model.dart';
import '../../presentation/view_models/reports_view_model.dart';

final GetIt serviceLocator = GetIt.instance;

class ServiceLocator {
  static Future<void> setup() async {
    // تأكد من مسح أي تسجيلات سابقة (مهم للـ hot reload)
    if (serviceLocator.isRegistered<LocalDatabase>()) {
      await serviceLocator.reset();
    }
    
    // ==================== 1. Core Services ====================
    
    // Database
    serviceLocator.registerLazySingleton<LocalDatabase>(
      () => LocalDatabase(),
    );
    
    // ==================== 2. Repositories ====================
    
    // Car Repository
    serviceLocator.registerLazySingleton<CarRepository>(
      () => CarRepositoryImpl(
        serviceLocator<LocalDatabase>(),
      ),
    );
    
    // Expense Repository
    serviceLocator.registerLazySingleton<ExpenseRepository>(
      () => ExpenseRepositoryImpl(
        serviceLocator<LocalDatabase>(),
      ),
    );
    
    // Notification Service (Dummy implementation for now)
    serviceLocator.registerLazySingleton<NotificationService>(
      () => DummyNotificationService(),
    );
    
    // ==================== 3. Use Cases ====================
    
    // Car Use Cases
    serviceLocator.registerLazySingleton<GetCarsUseCase>(
      () => GetCarsUseCase(
        serviceLocator<CarRepository>(),
      ),
    );
    
    serviceLocator.registerLazySingleton<AddCarUseCase>(
      () => AddCarUseCase(
        serviceLocator<CarRepository>(),
      ),
    );
    
    serviceLocator.registerLazySingleton<DeleteCarUseCase>(
      () => DeleteCarUseCase(
        serviceLocator<CarRepository>(),
      ),
    );
    
    // Expense Use Cases
    serviceLocator.registerLazySingleton<GetExpensesUseCase>(
      () => GetExpensesUseCase(
        serviceLocator<ExpenseRepository>(),
      ),
    );
    
    serviceLocator.registerLazySingleton<AddExpenseUseCase>(
      () => AddExpenseUseCase(
        expenseRepository: serviceLocator<ExpenseRepository>(),
        notificationService: serviceLocator<NotificationService>(),
      ),
    );
    
    serviceLocator.registerLazySingleton<GetExpenseStatisticsUseCase>(
      () => GetExpenseStatisticsUseCase(
        serviceLocator<ExpenseRepository>(),
      ),
    );
    
    // ==================== 4. View Models ====================
    
    // Dashboard View Model - تسجيل كـ factory (ينشأ جديد كل مرة)
    serviceLocator.registerFactory<DashboardViewModel>(
      () => DashboardViewModel(
        getCarsUseCase: serviceLocator<GetCarsUseCase>(),
        getStatisticsUseCase: serviceLocator<GetExpenseStatisticsUseCase>(),
        getExpensesUseCase: serviceLocator<GetExpensesUseCase>(),
      ),
    );
    
    // Cars View Model - تسجيل كـ factory
    serviceLocator.registerFactory<CarsViewModel>(
      () => CarsViewModel(
        getCarsUseCase: serviceLocator<GetCarsUseCase>(),
        addCarUseCase: serviceLocator<AddCarUseCase>(),
        deleteCarUseCase: serviceLocator<DeleteCarUseCase>(),
      ),
    );
    
    // Add Expense View Model - تسجيل كـ factory
    serviceLocator.registerFactory<AddExpenseViewModel>(
      () => AddExpenseViewModel(
        addExpenseUseCase: serviceLocator<AddExpenseUseCase>(),
        getCarsUseCase: serviceLocator<GetCarsUseCase>(),
      ),
    );
    
    // Reports View Model - تسجيل كـ factory
    serviceLocator.registerFactory<ReportsViewModel>(
      () => ReportsViewModel(
        getExpensesUseCase: serviceLocator<GetExpensesUseCase>(),
        getStatisticsUseCase: serviceLocator<GetExpenseStatisticsUseCase>(),
        getCarsUseCase: serviceLocator<GetCarsUseCase>(),
      ),
    );
  }
}

// ==================== Dummy Notification Service ====================

class DummyNotificationService implements NotificationService {
  @override
  Future<void> scheduleRecurringExpenseNotification(Expense expense) async {
    print('[Notification Service] Scheduled notification for expense: ${expense.id}');
    return Future.value();
  }
  
  @override
  Future<void> cancelNotification(String expenseId) async {
    print('[Notification Service] Cancelled notification for expense: $expenseId');
    return Future.value();
  }
}