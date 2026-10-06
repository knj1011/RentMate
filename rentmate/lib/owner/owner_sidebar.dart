import 'package:flutter/material.dart';
import 'add_property_screen.dart';
import '../contact_us_screen.dart';
import '../review_rating_screen.dart';
import '../setting_screen.dart';

class OwnerSidebarScreen extends StatelessWidget {
  const OwnerSidebarScreen({super.key});

  // ============================================================
  // COLORS
  // ============================================================

  static const Color backgroundColor = Color(0xFFF7F5E9);
  static const Color cardColor = Color(0xFFE8E2CC);
  static const Color primaryGreen = Color(0xFF638B3D);
  static const Color darkGreen = Color(0xFF467238);
  static const Color iconColor = Color(0xFF4F5A53);

  // ============================================================
  // MESSAGE
  // ============================================================

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 15)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: darkGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ============================================================
  // ADD PROPERTY
  // ============================================================

  void openAddProperty(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddPropertyScreen()),
    );
  }

  // ============================================================
  // REVIEW & RATING
  // ============================================================

  void openReviewRating(BuildContext context) {
    int rating = 0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(Icons.star_outline, color: primaryGreen),
                  SizedBox(width: 10),
                  Text(
                    "Review & Rating",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "How was your RentMate experience?",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // STAR RATING
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          onPressed: () {
                            setDialogState(() {
                              rating = index + 1;
                            });
                          },
                          icon: Icon(
                            index < rating ? Icons.star : Icons.star_border,
                            size: 32,
                            color: Colors.orange,
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: "Write your review...",
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: darkGreen),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (rating == 0) {
                      showMessage(context, "Please select a rating");
                      return;
                    }

                    Navigator.pop(context);
                    showMessage(context, "Thank you for your review!");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Submit"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================================================
  // SETTINGS
  // ============================================================

  void openSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        bool notifications = true;
        bool darkMode = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(Icons.settings_outlined, color: primaryGreen),
                  SizedBox(width: 10),
                  Text(
                    "Settings",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text("Notifications"),
                    subtitle: const Text("Receive property updates"),
                    value: notifications,
                    activeColor: primaryGreen,
                    onChanged: (value) {
                      setDialogState(() {
                        notifications = value;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text("Dark Mode"),
                    subtitle: const Text("Change application appearance"),
                    value: darkMode,
                    activeColor: primaryGreen,
                    onChanged: (value) {
                      setDialogState(() {
                        darkMode = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    showMessage(context, "Settings updated");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  void logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Logout",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Are you sure you want to logout?",
            style: TextStyle(fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel", style: TextStyle(color: darkGreen)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                showMessage(context, "Logged out successfully");
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              child: const Text("Log Out"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // MENU ITEM WIDGET
  // ============================================================

  Widget menuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD1C9AE), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 23),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: iconColor,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.black45,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOGO SECTION
  // ============================================================

  Widget logoSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 25),
      decoration: const BoxDecoration(
        color: Color(0xFFEDE9D6),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 85,
            height: 85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF7F5E9),
              border: Border.all(color: const Color(0xFF8CAF45), width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.home_work_outlined,
              size: 48,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "RentMate",
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            "Room • PG • Flat Finder",
            style: TextStyle(fontSize: 11, color: Color(0xFF6F8055)),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD METHOD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          "Menu",
          style: TextStyle(
            color: darkGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    logoSection(),
                    const SizedBox(height: 15),

                    // ADD PROPERTY
                    menuItem(
                      context: context,
                      icon: Icons.book_online_outlined,
                      title: "Add Property",
                      onTap: () => openAddProperty(context),
                    ),

                    // REVIEW & RATING
                    menuItem(
                      context: context,
                      icon: Icons.star_outline,
                      title: "Review & Rating",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ReviewRatingScreen(),
                          ),
                        );
                      },
                    ),

                    // CONTACT US
                    menuItem(
                      context: context,
                      icon: Icons.contact_support_outlined,
                      title: "Contact Us",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ContactUsScreen(),
                          ),
                        );
                      },
                    ),

                    // SETTINGS
                    menuItem(
                      context: context,
                      icon: Icons.settings_outlined,
                      title: "Settings",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),

                    // LOGOUT
                    menuItem(
                      context: context,
                      icon: Icons.logout,
                      title: "Log Out",
                      onTap: () => logout(context),
                    ),

                    const SizedBox(height: 25),

                    // FOOTER
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Text(
                        "RentMate • Find your perfect place",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
