import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:scaas_app/screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'widgets/theme.dart';
import 'services/push_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await PushService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme,
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}
