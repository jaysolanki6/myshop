import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Singin.dart';
import 'desborad.dart';

void main() async {
  // ફ્લટર બાઈન્ડિંગ શરૂ કરો
  WidgetsFlutterBinding.ensureInitialized();
  
  // Shared Preferences માંથી ડેટા મેળવો
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool? isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    // જો isLoggedIn true હોય તો સીધું ડેશબોર્ડ, નહિતર સાઈન-ઈન પેજ
    home: isLoggedIn ? const Desborad() : const Signin(),
  ));
}
