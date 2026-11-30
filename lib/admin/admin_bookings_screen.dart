import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_home_screen.dart';
import 'admin_users_screen.dart';
import 'admin_properties_screen.dart';
import 'admin_profile_screen.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  static const Color backgroundColor = Color(0xFFF8FAF8);
  static const Color primaryGreen = Color(0xFF638B3D);
  static const Color darkGreen = Color(0xFF1B3A1F);
  static const Color lightGreen = Color(0xFFE8F5E9);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Bottom navigation
  void _onBottomNavigationTap(int index) {
    if (index == 3) return;

    Widget destination;

    switch (index) {
      case 0:
        destination = const AdminHomeScreen();
        break;
      case 1:
        destination = const AdminUsersScreen();
        break;
      case 2:
        destination = const AdminPropertiesScreen();
        break;
      case 4:
        destination = const AdminProfileScreen();
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  // Read a value using multiple possible field names
  String _readValue(
    Map<String, dynamic> data,
    List<String> possibleKeys, {
    String fallback = 'Not available',
  }) {
    for (final key in possibleKeys) {
      final value = data[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return fallback;
  }

  // Read and format booking date
  String _formatDate(dynamic value) {
    if (value == null) return 'Not available';

    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    } else if (value is String) {
      date = DateTime.tryParse(value);

      // If date is already stored as formatted text
      if (date == null) return value;
    }

    if (date == null) return value.toString();

    final day = date.day.toString().padLeft(2, '0');
    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '$day ${monthNames[date.month - 1]} ${date.year}';
  }

  String _getBookingDate(Map<String, dynamic> data) {
    for (final key in ['date', 'bookingDate', 'createdAt', 'booking_date']) {
      if (data[key] != null) {
        return _formatDate(data[key]);
      }
    }

    return 'Not available';
  }

  String _getStatus(Map<String, dynamic> data) {
    return _readValue(data, [
      'status',
      'bookingStatus',
      'booking_status',
    ], fallback: 'Pending');
  }

  String _getStatusField(Map<String, dynamic> data) {
    if (data.containsKey('bookingStatus')) return 'bookingStatus';
    if (data.containsKey('booking_status')) return 'booking_status';
    return 'status';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'completed':
        return Colors.green;
      case 'rejected':
      case 'cancelled':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'completed':
        return Icons.check_circle;
      case 'rejected':
      case 'cancelled':
        return Icons.cancel;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.info_outline;
    }
  }

  // Update booking status in Firestore
  Future<void> _updateBookingStatus(
    String documentId,
    Map<String, dynamic> bookingData,
    String newStatus,
  ) async {
    try {
      final statusField = _getStatusField(bookingData);

      await _firestore.collection('bookings').doc(documentId).update({
        statusField: newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking $newStatus successfully'),
          backgroundColor: newStatus == 'Approved' ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Delete booking from Firestore
  Future<void> _deleteBooking(String documentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Booking'),
          content: const Text('Are you sure you want to delete this booking?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _firestore.collection('bookings').doc(documentId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool _matchesSearch(Map<String, dynamic> data) {
    if (searchQuery.trim().isEmpty) return true;

    final tenant = _readValue(data, [
      'tenant',
      'tenantName',
      'userName',
      'fullName',
    ], fallback: '');

    final property = _readValue(data, [
      'property',
      'propertyName',
      'title',
      'propertyTitle',
    ], fallback: '');

    final status = _getStatus(data);

    final query = searchQuery.toLowerCase();

    return tenant.toLowerCase().contains(query) ||
        property.toLowerCase().contains(query) ||
        status.toLowerCase().contains(query);
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.book_online_outlined, size: 70, color: Colors.grey),
          const SizedBox(height: 15),
          Text(
            message,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final booking = document.data();

    final tenant = _readValue(booking, [
      'tenant',
      'tenantName',
      'userName',
      'fullName',
    ]);

    final property = _readValue(booking, [
      'property',
      'propertyName',
      'title',
      'propertyTitle',
    ]);

    final date = _getBookingDate(booking);
    final status = _getStatus(booking);
    final statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property name
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.home_work_outlined,
                    color: primaryGreen,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    property,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete Booking',
                  onPressed: () => _deleteBooking(document.id),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Tenant
            Row(
              children: [
                const Icon(Icons.person_outline, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tenant: $tenant',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Date
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 19,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Date: $date',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Status and actions
            Row(
              children: [
                Flexible(
                  child: Chip(
                    avatar: Icon(
                      _getStatusIcon(status),
                      size: 18,
                      color: statusColor,
                    ),
                    label: Text(
                      status,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                    backgroundColor: statusColor.withValues(alpha: 0.10),
                    side: BorderSide.none,
                  ),
                ),

                const Spacer(),

                if (status.toLowerCase() == 'pending') ...[
                  IconButton(
                    tooltip: 'Approve',
                    onPressed: () {
                      _updateBookingStatus(document.id, booking, 'Approved');
                    },
                    icon: const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 27,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Reject',
                    onPressed: () {
                      _updateBookingStatus(document.id, booking, 'Rejected');
                    },
                    icon: const Icon(Icons.cancel, color: Colors.red, size: 27),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Manage Bookings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search tenant, property or status...',
                prefixIcon: const Icon(Icons.search, color: primaryGreen),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Firestore bookings
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firestore.collection('bookings').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildEmptyState('Error loading bookings');
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryGreen),
                  );
                }

                final allBookings = snapshot.data?.docs ?? [];

                final filteredBookings = allBookings.where((doc) {
                  return _matchesSearch(doc.data());
                }).toList();

                if (allBookings.isEmpty) {
                  return _buildEmptyState('No bookings available');
                }

                if (filteredBookings.isEmpty) {
                  return _buildEmptyState('No matching bookings found');
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredBookings.length,
                  itemBuilder: (context, index) {
                    return _buildBookingCard(filteredBookings[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),

      // Bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 10,
        onTap: _onBottomNavigationTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_work_outlined),
            activeIcon: Icon(Icons.home_work),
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
