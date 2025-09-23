import 'package:flutter/material.dart';
import 'package:red_task/app/screens/payment_screen.dart';
import 'package:red_task/app/screens/success_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Red App",
      home: PaymentSuccessScreen(),
    );
  }
}
