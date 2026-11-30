import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const RentMateApp());
}

class RentMateApp extends StatelessWidget {
  const RentMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RentMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF638B3D),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF638B3D)),
        scaffoldBackgroundColor: const Color(0xFFF7F5E9),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
  