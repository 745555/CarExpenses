// ignore_for_file: use_super_parameters

import 'package:ezoo/infrastructure/database/local_database.dart';
import 'package:ezoo/presentation/ui/screens/add_expense_screen.dart';
import 'package:ezoo/presentation/ui/screens/cars_screen.dart';
import 'package:ezoo/presentation/ui/screens/dashboard_screen.dart';
import 'package:ezoo/presentation/ui/screens/reports_screen.dart';
import 'package:ezoo/shared/di/service_locator.dart';
import 'package:ezoo/login_screen/login_screen.dart';
import 'package:ezoo/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart'; 


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تهيئة Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    ServiceLocator.setup();

    await serviceLocator<LocalDatabase>().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
   Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إدارة مصاريف السيارات',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.exo2TextTheme(ThemeData.light().textTheme),
      ),
     
      initialRoute: '/',
      routes: {
        '/': (context) =>  SplashScreen(),
        '/dashboard': (context) =>const DashboardScreen(),
        '/login': (context) =>  LoginScreen(),
        '/cars': (context) => const CarsScreen(),
        '/add-expense': (context) => const AddExpenseScreen(),
        '/reports': (context) => const ReportsScreen(),



      },
      debugShowCheckedModeBanner: false,
    );
  }
}