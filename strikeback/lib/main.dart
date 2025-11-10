import 'package:flutter/material.dart';
import 'screens/rewards_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StrikeBack',
      theme: ThemeData(
        primarySwatch: Colors.amber,
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Color(0xFFFFEB3B),
          elevation: 0,
        ),
      ),
      home: const RewardsScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

