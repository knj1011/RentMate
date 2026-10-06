import 'package:flutter/material.dart';
import 'package:flutter_application_1/register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tenant/home_screen.dart';
import 'admin/admin_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  // ==========================================================
  // VARIABLES
  // ==========================================================

  bool obscurePassword = true;
  bool rememberMe = false;

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  // ==========================================================
  // LOGIN FUNCTION
  // ==========================================================

  Future<void> loginUser() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    // --------------------------------------------------------
    // EMAIL VALIDATION
    // --------------------------------------------------------

    if (email.isEmpty) {
      showMessage("Please enter your email");
      return;
    }

    if (!email.contains("@")) {
      showMessage("Please enter a valid email");
      return;
    }

    // --------------------------------------------------------
    // PASSWORD VALIDATION
    // --------------------------------------------------------

    if (password.isEmpty) {
      showMessage("Please enter your password");
      return;
    }

    if (password.length < 6) {
      showMessage("Password must contain at least 6 characters");
      return;
    }

    // --------------------------------------------------------
    // GET SAVED ACCOUNT
    // --------------------------------------------------------

    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool accountExists = prefs.getBool('accountExists') ?? false;

    // ========================================================
    // NO ACCOUNT
    // ========================================================

    if (!accountExists) {
      showCreateAccountDialog();
      return;
    }

    // --------------------------------------------------------
    // GET SAVED DATA
    // --------------------------------------------------------

    String savedEmail = prefs.getString('email') ?? '';

    String savedPassword = prefs.getString('password') ?? '';

    String savedName = prefs.getString('name') ?? 'User';

    // ========================================================
    // CHECK EMAIL
    // ========================================================

    if (email != savedEmail) {
      showMessage("No account found with this email.");

      return;
    }

    // ========================================================
    // CHECK PASSWORD
    // ========================================================

    if (password != savedPassword) {
      showMessage("Incorrect password.");

      return;
    }

    // ========================================================
    // LOGIN SUCCESS
    // ========================================================

    await prefs.setBool('isLoggedIn', true);

    // --------------------------------------------------------
    // GO TO TENANT HOME
    // --------------------------------------------------------

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            HomeScreen(userName: savedName, userRole: 'Tenant'),
      ),
    );
  }

  // ==========================================================
  // OPEN ADMIN LOGIN
  // ==========================================================

  void openAdminLoginPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
    );
  }

  // ==========================================================
  // CREATE ACCOUNT MESSAGE
  // ==========================================================

  void showCreateAccountDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF7F5E9),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            "Account Not Found",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: const Text(
            "You don't have an account yet. "
            "Please create an account first.",
          ),

          actions: [
            // CANCEL
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Cancel",
                style: TextStyle(color: Color(0xFF638B3D)),
              ),
            ),

            // CREATE ACCOUNT
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                openRegisterPage();
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF638B3D),

                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              child: const Text("Create Account"),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // MESSAGE
  // ==========================================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 15)),

        behavior: SnackBarBehavior.floating,

        duration: const Duration(seconds: 2),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ==========================================================
  // REGISTER PAGE
  // ==========================================================

  void openRegisterPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  // ==========================================================
  // FORGOT PASSWORD
  // ==========================================================

  void forgotPassword() {
    final TextEditingController resetEmailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text(
            "Forgot Password?",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          content: TextField(
            controller: resetEmailController,

            keyboardType: TextInputType.emailAddress,

            decoration: InputDecoration(
              labelText: "Email Address",

              prefixIcon: const Icon(Icons.email_outlined),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          actions: [
            // CANCEL
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            // SEND
            ElevatedButton(
              onPressed: () {
                if (resetEmailController.text.trim().isEmpty) {
                  showMessage("Please enter your email");

                  return;
                }

                Navigator.pop(context);

                showMessage("Password reset link sent to your email");
              },

              child: const Text("Send"),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5E9),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),

                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      const SizedBox(height: 25),

                      // ==================================================
                      // LOGO
                      // ==================================================
                      Container(
                        width: 150,
                        height: 150,

                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F0DD),

                          borderRadius: BorderRadius.circular(20),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),

                              blurRadius: 15,

                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            Container(
                              width: 65,
                              height: 65,

                              decoration: BoxDecoration(
                                shape: BoxShape.circle,

                                border: Border.all(
                                  color: const Color(0xFF8CAF45),
                                  width: 3,
                                ),
                              ),

                              child: const Icon(
                                Icons.home_work_outlined,

                                size: 38,

                                color: Color(0xFF71983C),
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              "RentMate",
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF467238),
                              ),
                            ),

                            const SizedBox(height: 2),

                            const Text(
                              "Room • PG • Flat Finder",
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF6F8055),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ==================================================
                      // TITLE
                      // ==================================================
                      const Text(
                        "Welcome Back!",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        "Login to continue to RentMate",
                        style: TextStyle(fontSize: 15, color: Colors.black54),
                      ),

                      const SizedBox(height: 35),

                      // ==================================================
                      // EMAIL
                      // ==================================================
                      const Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          "Email Address",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextField(
                        controller: emailController,

                        keyboardType: TextInputType.emailAddress,

                        decoration: InputDecoration(
                          hintText: "Enter your email",

                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: Color(0xFF638B3D),
                          ),

                          filled: true,

                          fillColor: const Color(0xFFE5E0D1),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF638B3D),
                              width: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==================================================
                      // PASSWORD
                      // ==================================================
                      const Align(
                        alignment: Alignment.centerLeft,

                        child: Text(
                          "Password",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextField(
                        controller: passwordController,

                        obscureText: obscurePassword,

                        decoration: InputDecoration(
                          hintText: "Enter your password",

                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF638B3D),
                          ),

                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },

                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,

                              color: const Color(0xFF638B3D),
                            ),
                          ),

                          filled: true,

                          fillColor: const Color(0xFFE5E0D1),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF638B3D),
                              width: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ==================================================
                      // REMEMBER + FORGOT
                      // ==================================================
                      Row(
                        children: [
                          Checkbox(
                            value: rememberMe,

                            activeColor: const Color(0xFF638B3D),

                            onChanged: (value) {
                              setState(() {
                                rememberMe = value ?? false;
                              });
                            },
                          ),

                          const Text(
                            "Remember me",
                            style: TextStyle(fontSize: 14),
                          ),

                          const Spacer(),

                          TextButton(
                            onPressed: forgotPassword,

                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF527A31),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // ==================================================
                      // LOGIN BUTTON
                      // ==================================================
                      SizedBox(
                        width: double.infinity,

                        height: 52,

                        child: ElevatedButton(
                          onPressed: loginUser,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF638B3D),

                            foregroundColor: Colors.white,

                            elevation: 4,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),

                          child: const Text(
                            "Login",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==================================================
                      // REGISTER
                      // ==================================================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          const Text(
                            "Don't have an account?",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),

                          const SizedBox(width: 5),

                          TextButton(
                            onPressed: openRegisterPage,

                            child: const Text(
                              "Register",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF527A31),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // ==================================================
                      // LOGIN AS ADMIN
                      // ==================================================
                      const SizedBox(height: 5),

                      TextButton.icon(
                        onPressed: openAdminLoginPage,

                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          color: Color(0xFF638B3D),
                        ),

                        label: const Text(
                          "Login as Admin",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF527A31),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
