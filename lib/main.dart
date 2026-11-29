import 'package:flutter/material.dart';
import 'theme/kinetic_design_system.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/owner/owner_main_screen.dart';
import 'services/session_manager.dart';
import 'services/api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KineticEvApp());
}

class KineticEvApp extends StatelessWidget {
  const KineticEvApp({super.key});

  static Future<Map<String, dynamic>?> _initSession() async {
    final user = await SessionManager.loadUser();
    if (user != null && !SessionManager.hasValidToken) {
      await ApiService.refreshToken();
    }
    return user;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoltNetwork',
      debugShowCheckedModeBanner: false,
      theme: KineticThemeData.lightTheme,
      home: FutureBuilder<Map<String, dynamic>?>(
        future: _initSession(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFFF2F7F2),
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF1FA463)),
              ),
            );
          }
          final user = snapshot.data;
          if (user != null) {
            if (user['role'] == 'owner') {
              return const OwnerMainScreen();
            }
            return const MainScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}
