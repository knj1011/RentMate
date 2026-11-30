import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_home_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  // Controllers
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Admin Login Function
  Future<void> adminLogin() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    // Email validation
    if (email.isEmpty) {
      showMessage("Please enter admin email");
      return;
    }

    if (!email.contains("@")) {
      showMessage("Please enter a valid email");
      return;
    }

    // Password validation
    if (password.isEmpty) {
      showMessage("Please enter admin password");
      return;
    }

    if (password.length < 6) {
      showMessage("Password must contain at least 6 characters");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Step 1: Firebase Authentication Login
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      User? user = userCredential.user;

      if (user == null) {
        throw Exception("Unable to login");
      }

      // Step 2: Get Admin Profile from Firestore
      DocumentSnapshot adminDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      // Step 3: Check Admin Document
      if (!adminDoc.exists) {
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        showMessage("Admin profile not found");
        return;
      }

      // Step 4: Get Admin Data
      Map<String, dynamic> adminData = adminDoc.data() as Map<String, dynamic>;

      // Step 5: Verify Admin Role
      String role = (adminData['role'] ?? '').toString().toLowerCase();

      if (role != 'admin') {
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        showMessage("Access denied! You are not an admin.");
        return;
      }

      // Step 6: Get Admin Name
      String adminName = (adminData['fullName'] ?? adminData['name'] ?? 'Admin')
          .toString();

      // Step 7: Navigate to Admin Dashboard
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AdminHomeScreen(adminName: adminName),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        showMessage("Invalid admin email or password");
      } else if (e.code == 'invalid-email') {
        showMessage("Invalid email address");
      } else if (e.code == 'too-many-requests') {
        showMessage("Too many attempts. Try again later.");
      } else if (e.code == 'network-request-failed') {
        showMessage("Please check your internet connection");
      } else {
        showMessage(e.message ?? "Login failed");
      }
    } on FirebaseException catch (e) {
      // Sign out if Firestore verification fails
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      showMessage("Firestore error: ${e.message}");
    } catch (e) {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      showMessage("Something went wrong: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Show Message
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5E9),

      // AppBar
      appBar: AppBar(
        backgroundColor: const Color(0xFF638B3D),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Admin Login",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Admin Icon
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F0DD),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 75,
                    height: 75,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF8CAF45),
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_outlined,
                      size: 42,
                      color: Color(0xFF638B3D),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Title
              const Text(
                "Admin Login",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                "Login to manage your RentMate application",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),

              const SizedBox(height: 35),

              // Email Label
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Admin Email",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),

              const SizedBox(height: 8),

              // Email Field
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: "Enter admin email",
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

              // Password Label
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Password",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),

              const SizedBox(height: 8),

              // Password Field
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  hintText: "Enter admin password",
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

              const SizedBox(height: 30),

              // Login Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : adminLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF638B3D),
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Login as Admin",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 25),

              // Secure Admin Access Information
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFC8E6C9)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.security, color: Color(0xFF2E7D32)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Secure Admin Access\n"
                        "Only authorized administrators can login.",
                        style: TextStyle(
                          color: Color(0xFF1B3A1F),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
