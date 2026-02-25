import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Crypto App',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Color(0xFF0D1B2A),
        cardColor: Color(0xFF1B263B),
      ),
      locale: Locale('en'), // change to 'hi' or 'mr' to test
      home: SplashScreen(),
    );
  }
}