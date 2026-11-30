import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/booking_model.dart';
import '../services/booking_service.dart';
import '../services/notification_service.dart';
import 'owner_home_screen.dart';
import 'owner_properties_screen.dart';
import 'owner_profile.dart';

class OwnerBookingScreen extends StatefulWidget {
  const OwnerBookingScreen({super.key});

  @override
  State<OwnerBookingScreen> createState() => _OwnerBookingScreenState();
}

class _OwnerBookingScreenState extends State<OwnerBookingScreen> {
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color darkGreen = Color(0xFF1B3A1F);
  static const Color background = Color(0xFFF8FAF8);

  final BookingService _bookingService = BookingService();
  final NotificationService _notificationService = NotificationService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Set<String> _updatingBookings = {};

  void navigateTo(int index) {
    Widget? screen;

    if (index == 0) {
      screen = const OwnerHomeScreen();
    } else if (index == 1) {
      screen = const OwnerPropertiesScreen();
    } else if (index == 2) {
      return;
    } else if (index == 3) {
      screen = const OwnerProfileScreen();
    }

    if (screen != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => screen!),
      );
    }
  }

  // Update booking + property availability + notify tenant
  Future<void> updateStatus(BookingModel booking, String status) async {
    if (_updatingBookings.contains(booking.id)) return;

    setState(() {
      _updatingBookings.add(booking.id);
    });

    // Booking and property are updated together.
    final error = await _bookingService.updateBookingAndPropertyStatus(
      booking,
      status,
    );

    String? notificationError;

    if (error == null && (status == 'Confirmed' || status == 'Rejected')) {
      final title = status == 'Confirmed'
          ? 'Booking Confirmed!'
          : 'Booking Rejected';

      final message = status == 'Confirmed'
          ? 'Your booking for ${booking.propertyName} has been confirmed by the property owner.'
          : 'Your booking request for ${booking.propertyName} has been rejected by the property owner.';

      notificationError = await _notificationService.createNotification(
        receiverId: booking.tenantId,
        title: title,
        message: message,
        bookingId: booking.id,
      );
    }

    if (!mounted) return;

    setState(() {
      _updatingBookings.remove(booking.id);
    });

    String resultMessage;

    if (error != null) {
      resultMessage = error;
    } else if (notificationError != null) {
      resultMessage =
          'Booking updated, but notification failed: $notificationError';
    } else if (status == 'Confirmed') {
      resultMessage = 'Booking confirmed! Property marked as Booked.';
    } else if (status == 'Rejected') {
      resultMessage = 'Booking rejected! Property marked as Available.';
    } else {
      resultMessage = 'Booking completed! Property marked as Available.';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(resultMessage),
        backgroundColor: error == null && notificationError == null
            ? darkGreen
            : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Confirmed':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color getStatusBackground(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange.shade50;
      case 'Confirmed':
        return Colors.green.shade50;
      case 'Rejected':
        return Colors.red.shade50;
      case 'Completed':
        return Colors.blue.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Not available';

    const months = [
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final ownerId = _auth.currentUser?.uid;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Bookings',
          style: TextStyle(
            color: darkGreen,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: darkGreen),
      ),
      body: ownerId == null
          ? const Center(child: Text('Please login to view bookings'))
          : StreamBuilder<List<BookingModel>>(
              stream: _bookingService.getOwnerBookings(ownerId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryGreen),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Failed to load bookings:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final bookings = snapshot.data ?? [];

                final pendingCount = bookings
                    .where((b) => b.status == 'Pending')
                    .length;

                final confirmedCount = bookings
                    .where((b) => b.status == 'Confirmed')
                    .length;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: _summaryCard(
                              'Total',
                              bookings.length.toString(),
                              Icons.receipt_long_outlined,
                              primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _summaryCard(
                              'Pending',
                              pendingCount.toString(),
                              Icons.pending_actions,
                              Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _summaryCard(
                              'Confirmed',
                              confirmedCount.toString(),
                              Icons.check_circle_outline,
                              Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: bookings.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.calendar_month_outlined,
                                    size: 65,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'No bookings found',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: darkGreen,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'New tenant bookings will appear here.',
                                    style: TextStyle(color: Colors.grey),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: bookings.length,
                              itemBuilder: (context, index) {
                                return _bookingCard(bookings[index]);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        onTap: navigateTo,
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

  Widget _bookingCard(BookingModel booking) {
    final status = booking.status;
    final isUpdating = _updatingBookings.contains(booking.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.green.shade50,
                child: const Icon(
                  Icons.person_outline,
                  color: primaryGreen,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tenant',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.tenantName.isEmpty
                          ? 'Tenant'
                          : booking.tenantName,
                      style: const TextStyle(
                        color: darkGreen,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: getStatusBackground(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: getStatusColor(status),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(),
          const SizedBox(height: 10),

          _detailRow(
            Icons.home_work_outlined,
            'Property',
            booking.propertyName,
          ),
          const SizedBox(height: 12),
          _detailRow(Icons.location_on_outlined, 'Location', booking.location),
          const SizedBox(height: 12),
          _detailRow(Icons.phone_outlined, 'Mobile', booking.tenantPhone),
          const SizedBox(height: 12),
          _detailRow(Icons.email_outlined, 'Email', booking.tenantEmail),
          const SizedBox(height: 12),
          _detailRow(
            Icons.calendar_today_outlined,
            'Booking Date',
            formatDate(booking.bookingDate),
          ),
          const SizedBox(height: 12),
          _detailRow(Icons.access_time, 'Duration', booking.duration),
          const SizedBox(height: 12),
          _detailRow(
            Icons.people_outline,
            'Members',
            booking.members.toString(),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(Icons.currency_rupee, color: primaryGreen, size: 20),
              const SizedBox(width: 8),
              const Text('Monthly Rent:', style: TextStyle(color: Colors.grey)),
              const SizedBox(width: 5),
              Text(
                '₹${booking.price}',
                style: const TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          if (booking.message.isNotEmpty) ...[
            const SizedBox(height: 12),
            _detailRow(Icons.message_outlined, 'Message', booking.message),
          ],

          if (status == 'Pending') ...[
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isUpdating
                        ? null
                        : () => updateStatus(booking, 'Confirmed'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Accept'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isUpdating
                        ? null
                        : () => updateStatus(booking, 'Rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],

          if (status == 'Confirmed') ...[
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isUpdating
                    ? null
                    : () => updateStatus(booking, 'Completed'),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark as Completed'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryGreen,
                  side: const BorderSide(color: primaryGreen),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: primaryGreen, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 3),
              Text(
                value.isEmpty ? 'Not available' : value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: darkGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}
