import 'package:flutter/material.dart';
import 'login_screen.dart';

import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  // ============================================================
  // COLORS
  // ============================================================

  final Color backgroundColor = const Color(0xFFF8FAF8);
  final Color primaryGreen = const Color(0xFF2E7D32);
  final Color darkGreen = const Color(0xFF1B3A1F);
  final Color lightGreen = const Color(0xFFE8F5E9);
  final Color greyText = const Color(0xFF626862);

  // ============================================================
  // SETTINGS VARIABLES
  // ============================================================

  bool notificationsEnabled = true;
  bool emailNotifications = true;
  bool darkMode = false;
  bool showPhoneNumber = true;
  bool locationEnabled = true;
  bool autoSaveSearch = true;

  double searchRadius = 5;

  String selectedLanguage = "English";
  String selectedTheme = "System Default";

  // ============================================================
  // ANIMATION
  // ============================================================

  late AnimationController animationController;
  late Animation<double> fadeAnimation;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeIn,
    );

    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ============================================================
  // LANGUAGE DIALOG
  // ============================================================

  void showLanguageDialog() {
    String tempLanguage = selectedLanguage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                "Select Language",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    value: "English",
                    groupValue: tempLanguage,
                    activeColor: primaryGreen,
                    title: const Text("English"),
                    onChanged: (value) {
                      setDialogState(() {
                        tempLanguage = value!;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    value: "Gujarati",
                    groupValue: tempLanguage,
                    activeColor: primaryGreen,
                    title: const Text("Gujarati"),
                    onChanged: (value) {
                      setDialogState(() {
                        tempLanguage = value!;
                      });
                    },
                  ),
                  RadioListTile<String>(
                    value: "Hindi",
                    groupValue: tempLanguage,
                    activeColor: primaryGreen,
                    title: const Text("Hindi"),
                    onChanged: (value) {
                      setDialogState(() {
                        tempLanguage = value!;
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
                  child: Text("Cancel", style: TextStyle(color: greyText)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      selectedLanguage = tempLanguage;
                    });

                    Navigator.pop(context);

                    showMessage("Language changed to $selectedLanguage");
                  },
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
  // THEME BOTTOM SHEET
  // ============================================================

  void showThemeBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Choose Theme",
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              _themeOption(icon: Icons.phone_android, title: "System Default"),

              _themeOption(icon: Icons.light_mode, title: "Light"),

              _themeOption(icon: Icons.dark_mode, title: "Dark"),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _themeOption({required IconData icon, required String title}) {
    final bool selected = selectedTheme == title;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: selected ? lightGreen : Colors.grey.shade100,
        child: Icon(icon, color: selected ? primaryGreen : greyText),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: selected ? Icon(Icons.check_circle, color: primaryGreen) : null,
      onTap: () {
        setState(() {
          selectedTheme = title;
        });

        Navigator.pop(context);

        showMessage("$title theme selected");
      },
    );
  }

  // ============================================================
  // SEARCH RADIUS BOTTOM SHEET
  // ============================================================

  void showSearchRadius() {
    double tempRadius = searchRadius;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Icon(Icons.location_on, size: 45, color: Colors.green),

                  const SizedBox(height: 10),

                  const Text(
                    "Search Radius",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "${tempRadius.toInt()} km",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),

                  Slider(
                    value: tempRadius,
                    min: 1,
                    max: 20,
                    divisions: 19,
                    activeColor: primaryGreen,
                    label: "${tempRadius.toInt()} km",
                    onChanged: (value) {
                      setSheetState(() {
                        tempRadius = value;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          searchRadius = tempRadius;
                        });

                        Navigator.pop(context);

                        showMessage(
                          "Search radius updated to ${searchRadius.toInt()} km",
                        );
                      },
                      child: const Text(
                        "Save Radius",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // CLEAR SEARCH HISTORY
  // ============================================================

  void clearSearchHistory() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Clear Search History?",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "All your recent room and property searches will be removed.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel", style: TextStyle(color: greyText)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);
                showMessage("Search history cleared");
              },
              child: const Text("Clear"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // DELETE ACCOUNT
  // ============================================================

  void deleteAccount() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(
            Icons.warning_amber_rounded,
            color: Colors.red.shade600,
            size: 45,
          ),
          title: const Text(
            "Delete Account?",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "This action cannot be undone. Your RentMate account and related data may be permanently removed.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel", style: TextStyle(color: greyText)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // SETTINGS SECTION TITLE
  // ============================================================

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, top: 18, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: primaryGreen,
        ),
      ),
    );
  }

  // ============================================================
  // SETTINGS CARD
  // ============================================================

  Widget settingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: primaryGreen),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            subtitle,
            style: TextStyle(color: greyText, fontSize: 12),
          ),
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  void logout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Logout",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text("Are you sure you want to logout from RentMate?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel", style: TextStyle(color: greyText)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Settings",
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        iconTheme: IconThemeData(color: darkGreen),
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: FadeTransition(
        opacity: fadeAnimation,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ==================================================
            // ACCOUNT
            // ==================================================
            sectionTitle("ACCOUNT"),

            settingsCard(
              icon: Icons.person_outline,
              title: "Edit Profile",
              subtitle: "Update your personal information",
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: greyText,
              ),
              onTap: () {
                showMessage("Edit Profile selected");
              },
            ),

            settingsCard(
              icon: Icons.lock_outline,
              title: "Change Password",
              subtitle: "Update your account password",
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: greyText,
              ),
              onTap: () {
                showMessage("Change Password selected");
              },
            ),

            // ==================================================
            // NOTIFICATIONS
            // ==================================================
            sectionTitle("NOTIFICATIONS"),

            settingsCard(
              icon: Icons.notifications_outlined,
              title: "Push Notifications",
              subtitle: "Receive RentMate updates",
              trailing: Switch(
                value: notificationsEnabled,
                activeColor: primaryGreen,
                onChanged: (value) {
                  setState(() {
                    notificationsEnabled = value;
                  });

                  showMessage(
                    value ? "Notifications enabled" : "Notifications disabled",
                  );
                },
              ),
            ),

            settingsCard(
              icon: Icons.email_outlined,
              title: "Email Notifications",
              subtitle: "Receive property recommendations",
              trailing: Switch(
                value: emailNotifications,
                activeColor: primaryGreen,
                onChanged: (value) {
                  setState(() {
                    emailNotifications = value;
                  });
                },
              ),
            ),

            // ==================================================
            // APP PREFERENCES
            // ==================================================
            sectionTitle("APP PREFERENCES"),

            settingsCard(
              icon: Icons.language,
              title: "Language",
              subtitle: selectedLanguage,
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: greyText,
              ),
              onTap: showLanguageDialog,
            ),

            settingsCard(
              icon: Icons.palette_outlined,
              title: "Appearance",
              subtitle: selectedTheme,
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: greyText,
              ),
              onTap: showThemeBottomSheet,
            ),

            settingsCard(
              icon: Icons.dark_mode_outlined,
              title: "Dark Mode",
              subtitle: "Change application appearance",
              trailing: Switch(
                value: darkMode,
                activeColor: primaryGreen,
                onChanged: (value) {
                  setState(() {
                    darkMode = value;
                  });

                  showMessage(
                    value ? "Dark Mode enabled" : "Dark Mode disabled",
                  );
                },
              ),
            ),

            // ==================================================
            // LOCATION
            // ==================================================
            sectionTitle("LOCATION & SEARCH"),

            settingsCard(
              icon: Icons.location_on_outlined,
              title: "Location Services",
              subtitle: "Use location to find nearby properties",
              trailing: Switch(
                value: locationEnabled,
                activeColor: primaryGreen,
                onChanged: (value) {
                  setState(() {
                    locationEnabled = value;
                  });
                },
              ),
            ),

            settingsCard(
              icon: Icons.radar,
              title: "Search Radius",
              subtitle: "${searchRadius.toInt()} km around your location",
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: greyText,
              ),
              onTap: showSearchRadius,
            ),

            settingsCard(
              icon: Icons.bookmark_border,
              title: "Auto Save Searches",
              subtitle: "Automatically save your recent searches",
              trailing: Switch(
                value: autoSaveSearch,
                activeColor: primaryGreen,
                onChanged: (value) {
                  setState(() {
                    autoSaveSearch = value;
                  });
                },
              ),
            ),

            // ==================================================
            // PRIVACY
            // ==================================================
            sectionTitle("PRIVACY"),

            settingsCard(
              icon: Icons.phone_outlined,
              title: "Show Phone Number",
              subtitle: "Allow property owners to see your number",
              trailing: Switch(
                value: showPhoneNumber,
                activeColor: primaryGreen,
                onChanged: (value) {
                  setState(() {
                    showPhoneNumber = value;
                  });
                },
              ),
            ),

            // ==================================================
            // DATA
            // ==================================================
            sectionTitle("DATA & STORAGE"),

            settingsCard(
              icon: Icons.history,
              title: "Clear Search History",
              subtitle: "Remove your recent searches",
              trailing: Icon(Icons.delete_outline, color: Colors.red.shade400),
              onTap: clearSearchHistory,
            ),

            // ==================================================
            // ABOUT
            // ==================================================
            sectionTitle("ABOUT RENTMATE"),

            settingsCard(
              icon: Icons.info_outline,
              title: "About RentMate",
              subtitle: "Version 1.0.0",
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: greyText,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutScreen()),
                );
              },
            ),

            // ==================================================
            // DANGER ZONE
            // ==================================================
            sectionTitle("ACCOUNT ACTIONS"),

            settingsCard(
              icon: Icons.delete_forever_outlined,
              title: "Delete Account",
              subtitle: "Permanently delete your RentMate account",
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.red.shade400,
              ),
              onTap: deleteAccount,
            ),

            settingsCard(
              icon: Icons.logout,
              title: "Logout",
              subtitle: "Sign out from your RentMate account",
              trailing: Icon(Icons.logout, color: Colors.red.shade400),
              onTap: logout,
            ),

            const SizedBox(height: 30),

            Center(
              child: Column(
                children: [
                  Icon(Icons.home_work_outlined, color: primaryGreen, size: 32),
                  const SizedBox(height: 6),
                  Text(
                    "RentMate",
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "Find a place you can call home.",
                    style: TextStyle(color: greyText, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),

      // ========================================================
      // FLOATING ACTION BUTTON
      // ========================================================
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryGreen,
        onPressed: () {
          showMessage("Settings saved successfully");
        },
        child: const Icon(Icons.check, color: Colors.white),
      ),
    );
  }
}
