import 'package:flutter/material.dart';

import 'admin_users_screen.dart';
import 'admin_properties_screen.dart';
import 'admin_bookings_screen.dart';
import 'admin_profile_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  final String adminName;

  const AdminHomeScreen({super.key, this.adminName = "Admin"});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color backgroundColor = Color(0xFFF7F5E9);

  static const Color primaryGreen = Color(0xFF638B3D);

  static const Color darkGreen = Color(0xFF1B3A1F);

  static const Color lightGreen = Color(0xFFE8F5E9);

  // ==========================================================
  // BOTTOM NAVIGATION
  // ==========================================================

  int selectedIndex = 0;

  // ==========================================================
  // STATISTICS
  // ==========================================================

  final List<Map<String, dynamic>> statistics = [
    {"title": "Total Users", "value": "250", "icon": Icons.people_outline},
    {"title": "Properties", "value": "85", "icon": Icons.home_work_outlined},
    {"title": "Bookings", "value": "48", "icon": Icons.calendar_month_outlined},
    {"title": "Pending", "value": "12", "icon": Icons.pending_actions_outlined},
  ];

  // ==========================================================
  // QUICK ACTIONS
  // ==========================================================

  final List<Map<String, dynamic>> quickActions = [
    {"title": "Manage Users", "icon": Icons.people_alt_outlined},
    {"title": "Properties", "icon": Icons.apartment_outlined},
    {"title": "Bookings", "icon": Icons.book_online_outlined},
    {"title": "Feedback", "icon": Icons.feedback_outlined},
  ];

  // ==========================================================
  // RECENT ACTIVITIES
  // ==========================================================

  final List<Map<String, dynamic>> recentActivities = [
    {
      "title": "New user registered",
      "subtitle": "Kinjal joined RentMate",
      "icon": Icons.person_add_alt_1,
    },
    {
      "title": "New property added",
      "subtitle": "Furnished Single Room",
      "icon": Icons.add_home_work_outlined,
    },
    {
      "title": "New booking received",
      "subtitle": "Booking request #RM1024",
      "icon": Icons.calendar_today_outlined,
    },
    {
      "title": "New feedback received",
      "subtitle": "User submitted feedback",
      "icon": Icons.rate_review_outlined,
    },
  ];

  // ==========================================================
  // BOTTOM NAVIGATION
  // ==========================================================

  void onBottomNavigationTap(int index) {
    if (index == selectedIndex) {
      return;
    }

    switch (index) {
      // ======================================================
      // USERS
      // ======================================================

      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AdminUsersScreen()),
        );
        break;

      // ======================================================
      // PROPERTIES
      // ======================================================

      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AdminPropertiesScreen(),
          ),
        );
        break;

      // ======================================================
      // BOOKINGS
      // ======================================================

      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AdminBookingsScreen()),
        );
        break;

      // ======================================================
      // PROFILE
      // ======================================================

      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AdminProfileScreen()),
        );
        break;

      default:
        break;
    }
  }

  // ==========================================================
  // QUICK ACTION
  // ==========================================================

  void handleQuickAction(String title) {
    if (title == "Manage Users") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdminUsersScreen()),
      );
    } else if (title == "Properties") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdminPropertiesScreen()),
      );
    } else if (title == "Bookings") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdminBookingsScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("$title section coming soon"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ==========================================================
  // LOGOUT
  // ==========================================================

  void logout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            "Logout",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Cancel",
                style: TextStyle(color: primaryGreen),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                // Go back to Admin Login
                Navigator.pop(context);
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

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // ======================================================
      // APP BAR
      // ======================================================
      appBar: AppBar(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,

        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.admin_panel_settings_outlined,
                color: primaryGreen,
                size: 25,
              ),
            ),

            const SizedBox(width: 12),

            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "RentMate",
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Admin Panel",
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),

        actions: [
          // ==================================================
          // NOTIFICATION
          // ==================================================
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text("Notifications"),
                    content: const Text("You have 3 new notifications."),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text("Close"),
                      ),
                    ],
                  );
                },
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),

          // ==================================================
          // LOGOUT
          // ==================================================
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),

          const SizedBox(width: 5),
        ],
      ),

      // ======================================================
      // BODY
      // ======================================================
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // ==================================================
              // WELCOME
              // ==================================================
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          "Welcome, ${widget.adminName}!",
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: darkGreen,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          "Manage your RentMate application",
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: lightGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: primaryGreen,
                      size: 28,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // ==================================================
              // DASHBOARD
              // ==================================================
              const Text(
                "Dashboard",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),

              const SizedBox(height: 15),

              // ==================================================
              // STATISTICS
              // ==================================================
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),

                itemCount: statistics.length,

                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.55,
                ),

                itemBuilder: (context, index) {
                  final item = statistics[index];

                  return _buildStatisticsCard(
                    title: item["title"],
                    value: item["value"],
                    icon: item["icon"],
                  );
                },
              ),

              const SizedBox(height: 28),

              // ==================================================
              // QUICK ACTIONS
              // ==================================================
              const Text(
                "Quick Actions",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),

              const SizedBox(height: 15),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),

                itemCount: quickActions.length,

                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.35,
                ),

                itemBuilder: (context, index) {
                  final item = quickActions[index];

                  return _buildQuickActionCard(
                    title: item["title"],
                    icon: item["icon"],
                  );
                },
              ),

              const SizedBox(height: 28),

              // ==================================================
              // RECENT ACTIVITY
              // ==================================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  const Text(
                    "Recent Activity",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("All activities coming soon"),
                        ),
                      );
                    },
                    child: const Text(
                      "View All",
                      style: TextStyle(
                        color: primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // ==================================================
              // ACTIVITY LIST
              // ==================================================
              ListView.builder(
                shrinkWrap: true,

                physics: const NeverScrollableScrollPhysics(),

                itemCount: recentActivities.length,

                itemBuilder: (context, index) {
                  final activity = recentActivities[index];

                  return _buildActivityItem(
                    title: activity["title"],
                    subtitle: activity["subtitle"],
                    icon: activity["icon"],
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // ========================================================
      // BOTTOM NAVIGATION
      // ========================================================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,

        onTap: onBottomNavigationTap,

        type: BottomNavigationBarType.fixed,

        selectedItemColor: primaryGreen,

        unselectedItemColor: Colors.grey,

        backgroundColor: Colors.white,

        elevation: 10,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: "Users",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.home_work_outlined),
            activeIcon: Icon(Icons.home_work),
            label: "Properties",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: "Bookings",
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

  // ==========================================================
  // STATISTICS CARD
  // ==========================================================

  Widget _buildStatisticsCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Container(
                width: 40,
                height: 40,

                decoration: const BoxDecoration(
                  color: lightGreen,
                  shape: BoxShape.circle,
                ),

                child: Icon(icon, color: primaryGreen, size: 22),
              ),

              const Icon(Icons.more_horiz, color: Colors.grey),
            ],
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: darkGreen,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // QUICK ACTION CARD
  // ==========================================================

  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),

      onTap: () {
        handleQuickAction(title);
      },

      child: Container(
        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: const Color(0xFFE3E7DF)),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              width: 48,
              height: 48,

              decoration: const BoxDecoration(
                color: lightGreen,
                shape: BoxShape.circle,
              ),

              child: Icon(icon, color: primaryGreen, size: 25),
            ),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // ACTIVITY ITEM
  // ==========================================================

  Widget _buildActivityItem({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,

            decoration: const BoxDecoration(
              color: lightGreen,
              shape: BoxShape.circle,
            ),

            child: Icon(icon, color: primaryGreen, size: 23),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),

          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
