import 'package:flutter/material.dart';
import 'splashscreen.dart';
import 'app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyShop',
      theme: AppTheme.lightTheme,
      // SplashScreen handles the navigation logic (Login check)
      home: const SplashScreen(),
    );
  }
}
