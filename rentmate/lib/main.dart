import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tenant/home_screen.dart';
import 'login_screen.dart';

void main() {
  runApp(const RentMateApp());
}

class RentMateApp extends StatelessWidget {
  const RentMateApp({super.key});

  Future<Widget> checkUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool accountExists = prefs.getBool('accountExists') ?? false;

    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    // ----------------------------------------------------------
    // ACCOUNT EXISTS + USER IS LOGGED IN
    // ----------------------------------------------------------

    if (accountExists && isLoggedIn) {
      String name = prefs.getString('name') ?? 'User';

      return HomeScreen(userName: name, userRole: 'Tenant');
    }

    // ----------------------------------------------------------
    // NO ACCOUNT OR LOGGED OUT
    // ----------------------------------------------------------

    return const LoginScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'RentMate',

      theme: ThemeData(
        primaryColor: const Color(0xFF638B3D),
        scaffoldBackgroundColor: const Color(0xFFF7F5E9),
        fontFamily: 'Arial',
      ),

      home: FutureBuilder<Widget>(
        future: checkUser(),

        builder: (context, snapshot) {
          // ----------------------------------------------------
          // LOADING
          // ----------------------------------------------------

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFFF7F5E9),

              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF638B3D)),
              ),
            );
          }

          // ----------------------------------------------------
          // RESULT
          // ----------------------------------------------------

          if (snapshot.hasData) {
            return snapshot.data!;
          }

          return const HomeScreen();
        },
      ),
    );
  }
}
