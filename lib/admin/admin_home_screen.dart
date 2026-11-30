import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'admin_users_screen.dart';
import 'admin_properties_screen.dart';
import 'admin_bookings_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_notification.dart';
import 'admin_reviews_screen.dart';
import 'admin_contact_screen.dart';

import 'admin_dashboard_service.dart';

class AdminHomeScreen extends StatefulWidget {
  final String adminName;

  const AdminHomeScreen({super.key, this.adminName = "Admin"});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  static const Color backgroundColor = Color(0xFFF7F5E9);
  static const Color primaryGreen = Color(0xFF638B3D);
  static const Color darkGreen = Color(0xFF1B3A1F);
  static const Color lightGreen = Color(0xFFE8F5E9);

  final AdminDashboardService _dashboardService = AdminDashboardService();

  int selectedIndex = 0;

  late Future<bool> _adminVerification;
  Stream<AdminDashboardData>? _dashboardStream;

  @override
  void initState() {
    super.initState();

    _adminVerification = _dashboardService.verifyAdmin();

    _adminVerification
        .then((isAdmin) {
          if (!mounted) return;

          if (isAdmin) {
            setState(() {
              _dashboardStream = _dashboardService.watchDashboard();
            });
          }
        })
        .catchError((error) {
          debugPrint("Admin verification error: $error");
        });
  }

  // Notifications
  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminNotificationScreen()),
    );
  }

  // Contact Us
  void openContactScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminContactScreen()),
    );
  }

  // Bottom Navigation
  void onBottomNavigationTap(int index) {
    if (index == selectedIndex) return;

    switch (index) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
        );
        break;

      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminPropertiesScreen()),
        );
        break;

      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminBookingsScreen()),
        );
        break;

      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminProfileScreen()),
        );
        break;
    }
  }

  // Quick Actions
  void handleQuickAction(String title) {
    switch (title) {
      case "Bookings":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminBookingsScreen()),
        );
        break;

      case "Reviews":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminReviewsScreen()),
        );
        break;

      case "Contact Us":
        openContactScreen();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _adminVerification,
      builder: (context, verificationSnapshot) {
        if (verificationSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: backgroundColor,
            body: Center(child: CircularProgressIndicator(color: primaryGreen)),
          );
        }

        if (verificationSnapshot.hasError ||
            verificationSnapshot.data != true) {
          return _buildAccessDeniedScreen();
        }

        if (_dashboardStream == null) {
          return const Scaffold(
            backgroundColor: backgroundColor,
            body: Center(child: CircularProgressIndicator(color: primaryGreen)),
          );
        }

        return StreamBuilder<AdminDashboardData>(
          stream: _dashboardStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildErrorScreen(snapshot.error.toString());
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Scaffold(
                backgroundColor: backgroundColor,
                body: Center(
                  child: CircularProgressIndicator(color: primaryGreen),
                ),
              );
            }

            if (!snapshot.hasData) {
              return _buildErrorScreen("Dashboard data not available.");
            }

            return _buildDashboard(snapshot.data!);
          },
        );
      },
    );
  }

  // Main Dashboard
  Widget _buildDashboard(AdminDashboardData dashboard) {
    final statistics = [
      {
        "title": "Total Users",
        "value": dashboard.totalUsers.toString(),
        "icon": Icons.people_outline,
      },
      {
        "title": "Properties",
        "value": dashboard.totalProperties.toString(),
        "icon": Icons.home_work_outlined,
      },
      {
        "title": "Bookings",
        "value": dashboard.totalBookings.toString(),
        "icon": Icons.calendar_month_outlined,
      },
      {
        "title": "Pending",
        "value": dashboard.pendingBookings.toString(),
        "icon": Icons.pending_actions_outlined,
      },
    ];

    // Updated Quick Actions
    final quickActions = [
      {"title": "Bookings", "icon": Icons.book_online_outlined},
      {"title": "Reviews", "icon": Icons.rate_review_outlined},
      {"title": "Contact Us", "icon": Icons.support_agent_outlined},
    ];

    return Scaffold(
      backgroundColor: backgroundColor,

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
          IconButton(
            onPressed: openNotifications,
            icon: const Icon(Icons.notifications_none),
            tooltip: "Notifications",
          ),
          const SizedBox(width: 5),
        ],
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 32 : 18,
                vertical: 20,
              ),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome Section
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Welcome, ${widget.adminName}!",
                                  style: TextStyle(
                                    fontSize: isTablet ? 30 : 25,
                                    fontWeight: FontWeight.w800,
                                    color: darkGreen,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  "Manage your RentMate application",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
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

                      const SizedBox(height: 28),

                      // Dashboard Statistics
                      _sectionTitle("Dashboard"),

                      const SizedBox(height: 15),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: statistics.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isTablet ? 4 : 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: isTablet ? 1.35 : 1.55,
                        ),
                        itemBuilder: (context, index) {
                          final item = statistics[index];

                          return _buildStatisticsCard(
                            title: item["title"] as String,
                            value: item["value"] as String,
                            icon: item["icon"] as IconData,
                          );
                        },
                      ),

                      const SizedBox(height: 28),

                      // Quick Actions
                      _sectionTitle("Quick Actions"),

                      const SizedBox(height: 15),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: quickActions.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isTablet ? 3 : 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: isTablet ? 1.6 : 1.35,
                        ),
                        itemBuilder: (context, index) {
                          final item = quickActions[index];

                          return _buildQuickActionCard(
                            title: item["title"] as String,
                            icon: item["icon"] as IconData,
                          );
                        },
                      ),

                      const SizedBox(height: 28),

                      // Recent Activity
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _sectionTitle("Recent Activity"),

                          TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Showing latest activities"),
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

                      if (dashboard.recentActivities.isEmpty)
                        _buildEmptyActivity()
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dashboard.recentActivities.length,
                          itemBuilder: (context, index) {
                            final activity = dashboard.recentActivities[index];

                            return _buildActivityItem(
                              title:
                                  activity["title"]?.toString() ?? "Activity",
                              subtitle: activity["subtitle"]?.toString() ?? "",
                              icon: _getActivityIcon(
                                activity["type"]?.toString() ?? "",
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),

      // Bottom Navigation remains unchanged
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

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: darkGreen,
      ),
    );
  }

  // Activity Icon
  IconData _getActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case "user":
        return Icons.person_add_alt_1;
      case "property":
        return Icons.add_home_work_outlined;
      case "booking":
        return Icons.calendar_today_outlined;
      case "review":
        return Icons.rate_review_outlined;
      case "message":
        return Icons.message_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  // Statistics Card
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
            color: Colors.black.withValues(alpha: 0.05),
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

  // Quick Action Card
  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => handleQuickAction(title),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE3E7DF)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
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

  // Empty Activity
  Widget _buildEmptyActivity() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(Icons.history, size: 35, color: Colors.grey),
          SizedBox(height: 8),
          Text(
            "No recent activities found",
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  // Recent Activity Card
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
            color: Colors.black.withValues(alpha: 0.04),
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

  // Access Denied
  Widget _buildAccessDeniedScreen() {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 65, color: Colors.red),
              const SizedBox(height: 15),
              const Text(
                "Access Denied",
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Only authorized administrators can access this dashboard.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();

                  if (!mounted) return;

                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text("Logout"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Error Screen
  Widget _buildErrorScreen(String error) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        title: const Text("Dashboard Error"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 55, color: Colors.red),
              const SizedBox(height: 15),
              const Text(
                "Unable to load dashboard data",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _adminVerification = _dashboardService.verifyAdmin();
                    _dashboardStream = null;
                  });

                  _adminVerification.then((isAdmin) {
                    if (mounted && isAdmin) {
                      setState(() {
                        _dashboardStream = _dashboardService.watchDashboard();
                      });
                    }
                  });
                },
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
