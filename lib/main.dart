import 'package:flutter/material.dart';
import 'navigation/bottomNavbar.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Library App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const BottomNavbar(),
      debugShowCheckedModeBanner: false,
    );
  }
}
