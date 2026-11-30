import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'owner_data.dart';
import 'add_property_screen.dart';
import 'owner_properties_screen.dart';
import 'owner_booking_screen.dart';
import 'owner_messages_screen.dart';
import 'owner_profile.dart';

class OwnerHomeScreen extends StatefulWidget {
  final String userName;

  const OwnerHomeScreen({super.key, this.userName = 'Property Owner'});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get ownerId => FirebaseAuth.instance.currentUser?.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> get propertiesStream {
    return _firestore
        .collection('properties')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> get bookingsStream {
    return _firestore
        .collection('bookings')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots();
  }

  void navigate(int index) {
    Widget screen;

    switch (index) {
      case 1:
        screen = const OwnerPropertiesScreen();
        break;
      case 2:
        screen = const OwnerBookingScreen();
        break;
      case 3:
        screen = const OwnerProfileScreen();
        break;
      default:
        screen = OwnerHomeScreen(userName: widget.userName);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void openMessages() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OwnerMessagesScreen(userName: widget.userName),
      ),
    );
  }

  Future<void> openAddProperty() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = ownerId;

    return Scaffold(
      backgroundColor: OwnerColors.background,
      appBar: AppBar(
        backgroundColor: OwnerColors.background,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RentMate',
              style: TextStyle(
                color: OwnerColors.dark,
                fontWeight: FontWeight.bold,
                fontSize: 23,
              ),
            ),
            Text(
              'Owner Dashboard',
              style: TextStyle(color: OwnerColors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Messages',
            icon: const Icon(Icons.notifications_none, color: OwnerColors.dark),
            onPressed: openMessages,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: uid == null
          ? const Center(child: Text('Please login to view your dashboard.'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: propertiesStream,
              builder: (context, propertySnapshot) {
                if (propertySnapshot.hasError) {
                  return Center(
                    child: Text(
                      'Properties error:\n${propertySnapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (propertySnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final properties = propertySnapshot.data?.docs ?? [];

                final availableCount = properties.where((doc) {
                  final status = (doc.data()['availability'] ?? 'Available')
                      .toString()
                      .toLowerCase();

                  return status == 'available';
                }).length;

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: bookingsStream,
                  builder: (context, bookingSnapshot) {
                    if (bookingSnapshot.hasError) {
                      return Center(
                        child: Text(
                          'Bookings error:\n${bookingSnapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    if (bookingSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final bookings = bookingSnapshot.data?.docs ?? [];

                    final pendingCount = bookings.where((doc) {
                      return (doc.data()['status'] ?? 'Pending') == 'Pending';
                    }).length;

                    return RefreshIndicator(
                      onRefresh: () async {
                        await Future.delayed(const Duration(milliseconds: 400));
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        children: [
                          // Welcome card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: OwnerColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.person,
                                    size: 35,
                                    color: OwnerColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Welcome back,',
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                      Text(
                                        widget.userName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Text(
                                        'Manage your rental properties',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          const Text(
                            'Overview',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: OwnerColors.dark,
                            ),
                          ),

                          const SizedBox(height: 12),

                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.45,
                            children: [
                              _statCard(
                                'Properties',
                                properties.length.toString(),
                                Icons.apartment,
                              ),
                              _statCard(
                                'Available',
                                availableCount.toString(),
                                Icons.check_circle_outline,
                              ),
                              _statCard(
                                'Bookings',
                                bookings.length.toString(),
                                Icons.calendar_month,
                              ),
                              _statCard(
                                'Pending',
                                pendingCount.toString(),
                                Icons.hourglass_empty,
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          const Text(
                            'Quick Actions',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: OwnerColors.dark,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: _actionCard(
                                  icon: Icons.add_home_work,
                                  title: 'Add Property',
                                  onTap: openAddProperty,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _actionCard(
                                  icon: Icons.meeting_room_outlined,
                                  title: 'My Properties',
                                  onTap: () => navigate(1),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: _actionCard(
                                  icon: Icons.calendar_month,
                                  title: 'Bookings',
                                  onTap: () => navigate(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _actionCard(
                                  icon: Icons.chat_outlined,
                                  title: 'Messages',
                                  onTap: openMessages,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Properties',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: OwnerColors.dark,
                                ),
                              ),
                              TextButton(
                                onPressed: () => navigate(1),
                                child: const Text('View All'),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          if (properties.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(
                                child: Text('No properties added yet.'),
                              ),
                            )
                          else
                            ...properties.take(3).map((doc) {
                              final data = doc.data();

                              final title = (data['title'] ?? 'Property')
                                  .toString();
                              final location = (data['location'] ?? '')
                                  .toString();
                              final price =
                                  (data['price'] as num?)?.toDouble() ?? 0;
                              final status =
                                  (data['availability'] ?? 'Available')
                                      .toString();
                              final isAvailable =
                                  status.toLowerCase() == 'available';

                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: const CircleAvatar(
                                    backgroundColor: OwnerColors.lightGreen,
                                    child: Icon(
                                      Icons.home_outlined,
                                      color: OwnerColors.primary,
                                    ),
                                  ),
                                  title: Text(
                                    title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '$location\n₹${price.toStringAsFixed(0)}/month',
                                  ),
                                  isThreeLine: true,
                                  trailing: Icon(
                                    isAvailable
                                        ? Icons.check_circle
                                        : Icons.event_busy,
                                    color: isAvailable
                                        ? OwnerColors.primary
                                        : Colors.orange,
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
      bottomNavigationBar: OwnerBottomNav(currentIndex: 0, onTap: navigate),
      floatingActionButton: FloatingActionButton(
        backgroundColor: OwnerColors.primary,
        foregroundColor: Colors.white,
        tooltip: 'Add Property',
        onPressed: openAddProperty,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: OwnerColors.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: OwnerColors.dark,
            ),
          ),
          Text(title, style: const TextStyle(color: OwnerColors.grey)),
        ],
      ),
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: OwnerColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: OwnerColors.primary),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: OwnerColors.dark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
