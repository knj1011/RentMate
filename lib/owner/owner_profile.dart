import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter_application_1/auth/login_screen.dart';
import 'package:flutter_application_1/owner/edit_owner_profile.dart';
import 'package:flutter_application_1/change_password_dialog.dart';

import '../contact_us_screen.dart';
import 'owner_setting_screen.dart';
import 'owner_home_screen.dart';
import 'owner_properties_screen.dart';
import 'owner_booking_screen.dart';

class OwnerProfileScreen extends StatefulWidget {
  const OwnerProfileScreen({super.key});

  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen> {
  static const Color backgroundColor = Color(0xFFF7F5E9);
  static const Color primaryColor = Color(0xFF638B3D);
  static const Color darkGreen = Color(0xFF1B3A1F);
  static const Color cardColor = Color(0xFFF4F0E7);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  Stream<DocumentSnapshot<Map<String, dynamic>>> getOwnerProfile() {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();

    return _firestore.collection('users').doc(uid).snapshots();
  }

  void navigateToTab(int index) {
    Widget? screen;

    switch (index) {
      case 0:
        screen = const OwnerHomeScreen();
        break;
      case 1:
        screen = const OwnerPropertiesScreen();
        break;
      case 2:
        screen = const OwnerBookingScreen();
        break;
      case 3:
        return;
    }

    if (screen == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen!),
    );
  }

  void openContactUs() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContactUsScreen()),
    );
  }

  Future<void> editProfile({
    required String ownerName,
    required String ownerEmail,
    required String ownerPhone,
  }) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          fullName: ownerName,
          email: ownerEmail,
          mobile: ownerPhone,
        ),
      ),
    );

    if (!mounted || result != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        backgroundColor: primaryColor,
      ),
    );
  }

  void openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OwnerSettingsScreen()),
    );
  }

  void openChangePassword() {
    ChangePasswordDialog.show(context);
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  Widget profileInfo(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 25),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    color: darkGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget profileAction({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color titleColor = darkGreen,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(
          title,
          style: TextStyle(color: titleColor, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget buildProfileContent(Map<String, dynamic> data) {
    final authUser = FirebaseAuth.instance.currentUser;

    final ownerName =
        (data['fullName'] ?? data['name'] ?? authUser?.displayName ?? '')
            .toString();

    final ownerEmail = (data['email'] ?? authUser?.email ?? '').toString();

    final ownerPhone =
        (data['mobile'] ?? data['phone'] ?? data['contact'] ?? '').toString();

    final ownerLocation =
        (data['location'] ?? data['city'] ?? 'Rajkot, Gujarat').toString();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: primaryColor.withValues(alpha: 0.15),
                  child: const Icon(
                    Icons.person,
                    size: 55,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ownerName.isEmpty ? 'Property Owner' : ownerName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Property Owner',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 180,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      editProfile(
                        ownerName: ownerName,
                        ownerEmail: ownerEmail,
                        ownerPhone: ownerPhone,
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Profile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Personal Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 14),
          profileInfo(Icons.person_outline, 'Full Name', ownerName),
          profileInfo(Icons.email_outlined, 'Email Address', ownerEmail),
          profileInfo(Icons.phone_outlined, 'Mobile Number', ownerPhone),
          profileInfo(Icons.location_on_outlined, 'Location', ownerLocation),
          const SizedBox(height: 12),
          const Text(
            'Support & About Application',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          profileAction(
            icon: Icons.support_agent,
            title: 'Contact Us',
            onTap: openContactUs,
          ),
          profileAction(
            icon: Icons.settings_outlined,
            title: 'About Application',
            onTap: openSettings,
          ),
          profileAction(
            icon: Icons.lock_reset,
            title: 'Change Password',
            onTap: openChangePassword,
          ),
          profileAction(
            icon: Icons.logout,
            title: 'Logout',
            titleColor: Colors.red,
            onTap: logout,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkGreen,
        elevation: 0,
        title: const Text(
          'Owner Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: currentUserId == null
          ? const Center(child: Text('Please login first.'))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: getOwnerProfile(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Failed to load profile:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Center(
                    child: Text('Profile information not found.'),
                  );
                }

                final data = snapshot.data!.data() ?? {};
                return buildProfileContent(data);
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: navigateToTab,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.apartment_outlined),
            activeIcon: Icon(Icons.apartment),
            label: 'Properties',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
