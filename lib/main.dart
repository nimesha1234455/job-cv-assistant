import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; //  Firebase වින්‍යාසය ඇප් එකට එකතු වේ
import 'screens/login_screen.dart';

void main() async {
  // me peliya  aniwaryen thiyenna onii
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase Initialize kirima
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}