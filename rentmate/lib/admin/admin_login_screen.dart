import 'package:flutter/material.dart';

import 'admin_home_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() =>
      _AdminLoginScreenState();
}

class _AdminLoginScreenState
    extends State<AdminLoginScreen> {

  // ==========================================================
  // CONTROLLERS
  // ==========================================================

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  // ==========================================================
  // VARIABLES
  // ==========================================================

  bool obscurePassword = true;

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
  // ADMIN LOGIN FUNCTION
  // ==========================================================

  void adminLogin() {

    String email =
        emailController.text.trim();

    String password =
        passwordController.text.trim();

    // --------------------------------------------------------
    // EMAIL VALIDATION
    // --------------------------------------------------------

    if (email.isEmpty) {
      showMessage(
        "Please enter admin email",
      );
      return;
    }

    if (!email.contains("@")) {
      showMessage(
        "Please enter a valid email",
      );
      return;
    }

    // --------------------------------------------------------
    // PASSWORD VALIDATION
    // --------------------------------------------------------

    if (password.isEmpty) {
      showMessage(
        "Please enter admin password",
      );
      return;
    }

    if (password.length < 6) {
      showMessage(
        "Password must contain at least 6 characters",
      );
      return;
    }

    // ========================================================
    // STATIC ADMIN LOGIN
    // ========================================================

    if (email == "admin@rentmate.com" &&
        password == "admin123") {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const AdminHomeScreen(
            adminName: "Admin",
          ),
        ),
      );

    } else {

      showMessage(
        "Invalid admin email or password",
      );
    }
  }

  // ==========================================================
  // MESSAGE
  // ==========================================================

  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 15,
          ),
        ),

        behavior:
            SnackBarBehavior.floating,

        duration:
            const Duration(seconds: 2),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF7F5E9),

      // ======================================================
      // APP BAR
      // ======================================================

      appBar: AppBar(

        backgroundColor:
            const Color(0xFF638B3D),

        foregroundColor:
            Colors.white,

        elevation: 0,

        title: const Text(
          "Admin Login",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ======================================================
      // BODY
      // ======================================================

      body: SafeArea(

        child: SingleChildScrollView(

          padding:
              const EdgeInsets.symmetric(
            horizontal: 20,
          ),

          child: Column(

            children: [

              const SizedBox(
                height: 40,
              ),

              // ==================================================
              // ADMIN ICON
              // ==================================================

              Container(

                width: 130,
                height: 130,

                decoration:
                    BoxDecoration(

                  color:
                      const Color(
                    0xFFF3F0DD,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    25,
                  ),

                  boxShadow: [

                    BoxShadow(
                      color: Colors.black
                          .withOpacity(
                        0.08,
                      ),

                      blurRadius: 15,

                      offset:
                          const Offset(
                        0,
                        6,
                      ),
                    ),
                  ],
                ),

                child: Center(

                  child: Container(

                    width: 75,
                    height: 75,

                    decoration:
                        BoxDecoration(

                      shape:
                          BoxShape.circle,

                      border:
                          Border.all(
                        color:
                            const Color(
                          0xFF8CAF45,
                        ),
                        width: 3,
                      ),
                    ),

                    child: const Icon(
                      Icons
                          .admin_panel_settings_outlined,
                      size: 42,
                      color:
                          Color(
                        0xFF638B3D,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 25,
              ),

              // ==================================================
              // TITLE
              // ==================================================

              const Text(
                "Admin Login",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight:
                      FontWeight.w800,
                  color: Colors.black,
                ),
              ),

              const SizedBox(
                height: 7,
              ),

              const Text(
                "Login to manage your RentMate application",
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color:
                      Colors.black54,
                ),
              ),

              const SizedBox(
                height: 35,
              ),

              // ==================================================
              // EMAIL LABEL
              // ==================================================

              const Align(
                alignment:
                    Alignment.centerLeft,

                child: Text(
                  "Admin Email",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(
                height: 8,
              ),

              // ==================================================
              // EMAIL FIELD
              // ==================================================

              TextField(

                controller:
                    emailController,

                keyboardType:
                    TextInputType.emailAddress,

                decoration:
                    InputDecoration(

                  hintText:
                      "Enter admin email",

                  prefixIcon:
                      const Icon(
                    Icons.email_outlined,
                    color:
                        Color(
                      0xFF638B3D,
                    ),
                  ),

                  filled: true,

                  fillColor:
                      const Color(
                    0xFFE5E0D1,
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                    borderSide:
                        BorderSide.none,
                  ),

                  focusedBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                    borderSide:
                        const BorderSide(
                      color:
                          Color(
                        0xFF638B3D,
                      ),
                      width: 2,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              // ==================================================
              // PASSWORD LABEL
              // ==================================================

              const Align(
                alignment:
                    Alignment.centerLeft,

                child: Text(
                  "Password",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(
                height: 8,
              ),

              // ==================================================
              // PASSWORD FIELD
              // ==================================================

              TextField(

                controller:
                    passwordController,

                obscureText:
                    obscurePassword,

                decoration:
                    InputDecoration(

                  hintText:
                      "Enter admin password",

                  prefixIcon:
                      const Icon(
                    Icons.lock_outline,
                    color:
                        Color(
                      0xFF638B3D,
                    ),
                  ),

                  suffixIcon:
                      IconButton(

                    onPressed: () {

                      setState(() {

                        obscurePassword =
                            !obscurePassword;

                      });
                    },

                    icon: Icon(

                      obscurePassword
                          ? Icons
                              .visibility_outlined
                          : Icons
                              .visibility_off_outlined,

                      color:
                          const Color(
                        0xFF638B3D,
                      ),
                    ),
                  ),

                  filled: true,

                  fillColor:
                      const Color(
                    0xFFE5E0D1,
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                    borderSide:
                        BorderSide.none,
                  ),

                  focusedBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                    borderSide:
                        const BorderSide(
                      color:
                          Color(
                        0xFF638B3D,
                      ),
                      width: 2,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              // ==================================================
              // ADMIN LOGIN BUTTON
              // ==================================================

              SizedBox(

                width:
                    double.infinity,

                height: 52,

                child:
                    ElevatedButton(

                  onPressed:
                      adminLogin,

                  style:
                      ElevatedButton
                          .styleFrom(

                    backgroundColor:
                        const Color(
                      0xFF638B3D,
                    ),

                    foregroundColor:
                        Colors.white,

                    elevation: 4,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),

                  child:
                      const Text(
                    "Login as Admin",
                    style:
                        TextStyle(
                      fontSize: 17,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 25,
              ),

              // ==================================================
              // DEMO ADMIN ACCOUNT
              // ==================================================

              Container(

                width:
                    double.infinity,

                padding:
                    const EdgeInsets.all(
                  16,
                ),

                decoration:
                    BoxDecoration(

                  color:
                      const Color(
                    0xFFE8F5E9,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),

                  border:
                      Border.all(
                    color:
                        const Color(
                      0xFFC8E6C9,
                    ),
                  ),
                ),

                child: const Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Row(

                      children: [

                        Icon(
                          Icons.info_outline,
                          color:
                              Color(
                            0xFF2E7D32,
                          ),
                        ),

                        SizedBox(
                          width: 8,
                        ),

                        Text(
                          "Demo Admin Account",
                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            color:
                                Color(
                              0xFF1B3A1F,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: 10,
                    ),

                    Text(
                      "Email: admin@rentmate.com",
                    ),

                    SizedBox(
                      height: 4,
                    ),

                    Text(
                      "Password: admin123",
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}