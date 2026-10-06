import 'package:flutter/material.dart';

import 'owner_sidebar.dart';
import 'owner_messages_screen.dart';
import 'add_property_screen.dart';
import 'owner_properties_screen.dart';
import 'owner_booking_screen.dart';
import 'owner_profile.dart';

class OwnerHomeScreen extends StatefulWidget {
  final String userName;

  const OwnerHomeScreen({super.key, this.userName = "Property Owner"});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  int selectedBottomIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF6),

      // ============================================================
      // BOTTOM NAVIGATION
      // ============================================================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedBottomIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF638B3D),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 10,

        onTap: (index) {
          setState(() {
            selectedBottomIndex = index;
          });

          // Home
          if (index == 0) {
            return;
          }

          // Properties
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const OwnerPropertiesScreen(),
              ),
            );
          }

          // Bookings
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const OwnerBookingScreen(),
              ),
            );
          }

          // Profile
          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const OwnerProfileScreen(),
              ),
            );
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.apartment_outlined),
            activeIcon: Icon(Icons.apartment),
            label: "Properties",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: "Bookings",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),

      // ============================================================
      // BODY
      // ============================================================
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================================================
                // TOP BAR
                // ==================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // MENU BUTTON
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OwnerSidebarScreen(),
                          ),
                        );
                      },

                      child: Container(
                        height: 45,
                        width: 45,

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                            ),
                          ],
                        ),

                        child: const Icon(Icons.menu, color: Color(0xFF1B3A1F)),
                      ),
                    ),

                    // LOGO
                    const Text(
                      "RentMate",
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF467238),
                      ),
                    ),

                    // MESSAGE / NOTIFICATION BUTTON
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                OwnerMessagesScreen(userName: widget.userName),
                          ),
                        );
                      },

                      child: Container(
                        height: 45,
                        width: 45,

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                            ),
                          ],
                        ),

                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF1B3A1F),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // ==================================================
                // GREETING
                // ==================================================
                Text(
                  "Hello, ${widget.userName} 👋",

                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B3A1F),
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Manage your properties with ease.",

                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),

                const SizedBox(height: 22),

                // ==================================================
                // OWNER SUMMARY
                // Earnings REMOVED
                // ==================================================
                Row(
                  children: [
                    Expanded(
                      child: summaryCard(
                        icon: Icons.home_work_outlined,
                        title: "Properties",
                        value: "06",
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: summaryCard(
                        icon: Icons.people_outline,
                        title: "Tenants",
                        value: "14",
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: summaryCard(
                        icon: Icons.pending_actions_outlined,
                        title: "Bookings",
                        value: "04",
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: summaryCard(
                        icon: Icons.message_outlined,
                        title: "Messages",
                        value: "03",
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // ==================================================
                // QUICK ACTION
                // My Properties REMOVED
                // ==================================================
                const Text(
                  "Quick Actions",

                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B3A1F),
                  ),
                ),

                const SizedBox(height: 15),

                // Only Add Property remains
                SizedBox(
                  width: double.infinity,
                  child: quickAction(
                    icon: Icons.add_home_work_outlined,
                    title: "Add Property",

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddPropertyScreen(),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // ==================================================
                // RECENT BOOKINGS
                // ==================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    const Text(
                      "Recent Bookings",

                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B3A1F),
                      ),
                    ),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OwnerBookingScreen(),
                          ),
                        );
                      },

                      child: const Text(
                        "View All",

                        style: TextStyle(
                          color: Color(0xFF638B3D),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                bookingCard(
                  name: "Rahul Patel",
                  property: "Furnished Single Room",
                  date: "02 Oct 2026",
                  status: "Pending",
                ),

                const SizedBox(height: 12),

                bookingCard(
                  name: "Priya Shah",
                  property: "2 BHK Apartment",
                  date: "01 Oct 2026",
                  status: "Confirmed",
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),



      // ============================================================
      // FLOATING ADD PROPERTY BUTTON
      // ============================================================
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF638B3D),
        foregroundColor: Colors.white,
        elevation: 4,

        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddPropertyScreen()),
          );
        },

        child: const Icon(Icons.add),
      ),
    );
  }

  // ==============================================================
  // SUMMARY CARD
  // ==============================================================

  Widget summaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),

      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,

            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: const Color(0xFF638B3D), size: 23),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  value,

                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B3A1F),
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  title,

                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // QUICK ACTION
  // ==============================================================

  Widget quickAction({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),

        decoration: BoxDecoration(
          color: const Color(0xFF638B3D),
          borderRadius: BorderRadius.circular(17),
        ),

        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 30),

            const SizedBox(height: 9),

            Text(
              title,
              textAlign: TextAlign.center,

              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // BOOKING CARD
  // ==============================================================

  Widget bookingCard({
    required String name,
    required String property,
    required String date,
    required String status,
  }) {
    final bool pending = status == "Pending";

    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 9),
        ],
      ),

      child: Row(
        children: [
          CircleAvatar(
            radius: 25,

            backgroundColor: const Color(0xFFE8F5E9),

            child: Text(
              name[0],

              style: const TextStyle(
                color: Color(0xFF467238),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  name,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1B3A1F),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  property,

                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),

                const SizedBox(height: 3),

                Text(
                  date,

                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

            decoration: BoxDecoration(
              color: pending
                  ? const Color(0xFFFFF3CD)
                  : const Color(0xFFE8F5E9),

              borderRadius: BorderRadius.circular(10),
            ),

            child: Text(
              status,

              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,

                color: pending
                    ? Colors.orange.shade800
                    : const Color(0xFF467238),
              ),
            ),
          ),
        ],

      ),
    );
  }
}
