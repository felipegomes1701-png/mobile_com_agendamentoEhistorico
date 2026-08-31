import 'package:flutter/material.dart';
import 'telas/login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barbearia do Oráculo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF001E4F),
        primaryColor: const Color(0xFF2B99C4),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2B99C4),
          secondary: Color(0xFF155269),
          surface: Color(0xFF001E4F),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}