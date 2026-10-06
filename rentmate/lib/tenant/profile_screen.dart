import 'package:flutter/material.dart';

import '../login_screen.dart';
import '../contact_us_screen.dart';
import 'edit_profile.dart';

import 'home_screen.dart';
import 'location_screen.dart';
import 'save_page.dart';

const Color backgroundColor = Color(0xFFF8FAF8);
const Color primaryGreen = Color(0xFF2E7D32);
const Color darkGreen = Color(0xFF1B3A1F);
const Color lightGreen = Color(0xFFE8F5E9);
const Color greyText = Color(0xFF626862);
const Color cardColor = Colors.white;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  // ------------------------------------------------------------
  // USER DATA
  // ------------------------------------------------------------

  String userName = "Kinjal Solanki";
  String email = "kinjal@example.com";
  String phone = "+91 98765 43210";
  String city = "Rajkot";

  String selectedPreference = "Student";
  double budget = 5000;

  bool notificationsEnabled = true;
  bool showPhoneNumber = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Profile is the 4th bottom navigation item.
  final int selectedBottomIndex = 3;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // BOTTOM NAVIGATION
  // ------------------------------------------------------------

  void bottomNavigationTap(int index) {
    // HOME
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
      return;
    }

    // LOCATION
    if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LocationScreen()),
      );
      return;
    }

    // SAVED PROPERTIES
    if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SavePage()),
      );
      return;
    }

    // PROFILE
    if (index == 3) {
      return;
    }
  }

  // ------------------------------------------------------------
  // EDIT PROFILE
  // ------------------------------------------------------------

  Future<void> editProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          name: userName,
          email: email,
          phone: phone,
          city: city,
        ),
      ),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        userName = result["name"] ?? userName;
        email = result["email"] ?? email;
        phone = result["phone"] ?? phone;
        city = result["city"] ?? city;
      });

      showMessage("Profile updated successfully");
    }
  }

  // ------------------------------------------------------------
  // MESSAGE
  // ------------------------------------------------------------

  void showMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ------------------------------------------------------------
  // PREFERENCE DIALOG
  // ------------------------------------------------------------

  void showPreferenceDialog() {
    String tempPreference = selectedPreference;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                "Preferred User Type",
                style: TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    value: "Student",
                    groupValue: tempPreference,
                    activeColor: primaryGreen,
                    title: const Text("Student"),
                    onChanged: (value) {
                      setDialogState(() {
                        tempPreference = value!;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    value: "Working Professional",
                    groupValue: tempPreference,
                    activeColor: primaryGreen,
                    title: const Text("Working Professional"),
                    onChanged: (value) {
                      setDialogState(() {
                        tempPreference = value!;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    value: "Any",
                    groupValue: tempPreference,
                    activeColor: primaryGreen,
                    title: const Text("Any"),
                    onChanged: (value) {
                      setDialogState(() {
                        tempPreference = value!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: greyText),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedPreference = tempPreference;
                    });

                    Navigator.pop(context);

                    showMessage("Preference updated");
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

  // ------------------------------------------------------------
  // BUDGET BOTTOM SHEET
  // ------------------------------------------------------------

  void showBudgetSheet() {
    double tempBudget = budget;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Monthly Budget",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "₹${tempBudget.toInt()} / month",
                    style: const TextStyle(
                      fontSize: 18,
                      color: primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Slider(
                    value: tempBudget,
                    min: 2000,
                    max: 20000,
                    divisions: 36,
                    activeColor: primaryGreen,
                    inactiveColor: lightGreen,
                    label: "₹${tempBudget.toInt()}",
                    onChanged: (value) {
                      setSheetState(() {
                        tempBudget = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          budget = tempBudget;
                        });

                        Navigator.pop(context);

                        showMessage("Budget updated");
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "Save Budget",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------
  // LOGOUT
  // ------------------------------------------------------------

  void logout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Logout",
            style: TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
          ),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel", style: TextStyle(color: greyText)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------
  // PROFILE AVATAR
  // ------------------------------------------------------------

  Widget profileAvatar() {
    return Container(
      width: 95,
      height: 95,
      decoration: BoxDecoration(
        color: lightGreen,
        shape: BoxShape.circle,
        border: Border.all(color: primaryGreen, width: 3),
      ),
      child: const Center(
        child: Icon(Icons.person, size: 52, color: primaryGreen),
      ),
    );
  }

  // ------------------------------------------------------------
  // INFO ROW
  // ------------------------------------------------------------

  Widget infoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryGreen, size: 21),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: greyText),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // OPTION TILE
  // ------------------------------------------------------------

  Widget optionTile({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryGreen),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: greyText),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: darkGreen,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios, size: 16, color: greyText),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // ----------------------------------------------------------
      // APP BAR
      // ----------------------------------------------------------
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,

        title: const Text(
          "My Profile",
          style: TextStyle(
            color: darkGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(color: darkGreen),

        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout_outlined, color: primaryGreen),
          ),
          const SizedBox(width: 6),
        ],
      ),

      // ----------------------------------------------------------
      // BODY
      // ----------------------------------------------------------
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ------------------------------------------------
                // PROFILE HEADER
                // ------------------------------------------------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      profileAvatar(),

                      const SizedBox(height: 14),

                      Text(
                        userName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: greyText),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "RentMate User",
                          style: TextStyle(
                            color: primaryGreen,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: editProfile,
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Edit Profile",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // ------------------------------------------------
                // PERSONAL INFORMATION
                // ------------------------------------------------
                const Text(
                  "Personal Information",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      infoRow(
                        icon: Icons.person_outline,
                        title: "Full Name",
                        value: userName,
                      ),

                      Divider(color: Colors.grey.shade200, height: 1),

                      infoRow(
                        icon: Icons.email_outlined,
                        title: "Email",
                        value: email,
                      ),

                      Divider(color: Colors.grey.shade200, height: 1),

                      infoRow(
                        icon: Icons.phone_outlined,
                        title: "Phone Number",
                        value: showPhoneNumber ? phone : "Hidden",
                      ),

                      Divider(color: Colors.grey.shade200, height: 1),

                      infoRow(
                        icon: Icons.location_city_outlined,
                        title: "City",
                        value: city,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // ------------------------------------------------
                // RENTING PREFERENCES
                // ------------------------------------------------
                const Text(
                  "Renting Preferences",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 12),

                optionTile(
                  icon: Icons.people_outline,
                  title: "Preferred User Type",
                  value: selectedPreference,
                  onTap: showPreferenceDialog,
                ),

                const SizedBox(height: 12),

                optionTile(
                  icon: Icons.currency_rupee,
                  title: "Monthly Budget",
                  value: "₹${budget.toInt()} / month",
                  onTap: showBudgetSheet,
                ),

                const SizedBox(height: 25),

                // ------------------------------------------------
                // SETTINGS
                // ------------------------------------------------
                const Text(
                  "Settings",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: notificationsEnabled,
                        activeColor: primaryGreen,
                        title: const Text(
                          "Notifications",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: darkGreen,
                          ),
                        ),
                        subtitle: const Text(
                          "Receive RentMate notifications",
                          style: TextStyle(fontSize: 12, color: greyText),
                        ),
                        secondary: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: lightGreen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_none,
                            color: primaryGreen,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            notificationsEnabled = value;
                          });
                        },
                      ),

                      Divider(height: 1, color: Colors.grey.shade200),

                      SwitchListTile(
                        value: showPhoneNumber,
                        activeColor: primaryGreen,
                        title: const Text(
                          "Show Phone Number",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: darkGreen,
                          ),
                        ),
                        subtitle: const Text(
                          "Allow others to see your phone number",
                          style: TextStyle(fontSize: 12, color: greyText),
                        ),
                        secondary: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: lightGreen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.phone_outlined,
                            color: primaryGreen,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            showPhoneNumber = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // ------------------------------------------------
                // CONTACT US
                // ------------------------------------------------
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ContactUsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.support_agent_outlined,
                      color: primaryGreen,
                    ),
                    label: const Text(
                      "Contact Us",
                      style: TextStyle(
                        color: primaryGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: primaryGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ------------------------------------------------
                // LOGOUT
                // ------------------------------------------------
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: logout,
                    icon: const Icon(
                      Icons.logout_outlined,
                      color: Colors.white,
                    ),
                    label: const Text(
                      "Logout",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // ----------------------------------------------------------
      // BOTTOM NAVIGATION
      // ----------------------------------------------------------
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedBottomIndex,

        type: BottomNavigationBarType.fixed,

        backgroundColor: Colors.white,

        selectedItemColor: Colors.black,

        unselectedItemColor: Colors.grey,

        selectedFontSize: 11,

        unselectedFontSize: 11,

        elevation: 8,

        onTap: bottomNavigationTap,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Home",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            activeIcon: Icon(Icons.location_on),
            label: "Location",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: "Saved",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
  