import 'package:flutter/material.dart';
import 'theme/kinetic_design_system.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const KineticEvApp());
}

class KineticEvApp extends StatelessWidget {
  const KineticEvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoltNetwork',
      debugShowCheckedModeBanner: false,
      theme: KineticThemeData.lightTheme,
      home: const LoginScreen(),
    );
  }
}
