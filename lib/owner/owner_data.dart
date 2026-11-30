
import 'package:flutter/material.dart';

class OwnerColors {
  static const Color background = Color(0xFFF7F5E9);
  static const Color primary = Color(0xFF638B3D);
  static const Color dark = Color(0xFF1B3A1F);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color card = Color(0xFFF4F0E7);
  static const Color white = Colors.white;
  static const Color grey = Color(0xFF757575);
}

class OwnerProperty {
  final String id;
  String title;
  String location;
  String type;
  String description;
  double rent;
  int bedrooms;
  bool furnished;
  bool available;

  OwnerProperty({
    required this.id,
    required this.title,
    required this.location,
    required this.type,
    required this.description,
    required this.rent,
    required this.bedrooms,
    required this.furnished,
    this.available = true,
  });
}

class OwnerBooking {
  final String id;
  final String tenantName;
  final String propertyName;
  final String date;
  String status;

  OwnerBooking({
    required this.id,
    required this.tenantName,
    required this.propertyName,
    required this.date,
    this.status = 'Pending',
  });
}

class OwnerMessage {
  final String tenantName;
  final String propertyName;
  final List<String> messages;

  OwnerMessage({
    required this.tenantName,
    required this.propertyName,
    List<String>? messages,
  }) : messages = messages ?? [];
}

class OwnerData {
  static final List<OwnerProperty> properties = [
    OwnerProperty(
      id: 'P101',
      title: 'Furnished Single Room',
      location: 'Rajkot, Gujarat',
      type: 'Room',
      description: 'A comfortable furnished room for students.',
      rent: 4000,
      bedrooms: 1,
      furnished: true,
    ),
    OwnerProperty(
      id: 'P102',
      title: 'Boys Hostel Room',
      location: 'Kalawad Road, Rajkot',
      type: 'PG',
      description: 'A clean PG room with basic facilities.',
      rent: 5000,
      bedrooms: 1,
      furnished: true,
    ),
    OwnerProperty(
      id: 'P103',
      title: '1 BHK Apartment',
      location: '150 Feet Ring Road, Rajkot',
      type: 'Flat',
      description: 'A spacious one-bedroom apartment.',
      rent: 8500,
      bedrooms: 1,
      furnished: false,
      available: false,
    ),
  ];

  static final List<OwnerBooking> bookings = [
    OwnerBooking(
      id: 'RM1024',
      tenantName: 'Rahul Patel',
      propertyName: 'Furnished Single Room',
      date: '10 Oct 2026',
    ),
    OwnerBooking(
      id: 'RM1025',
      tenantName: 'Priya Shah',
      propertyName: 'Boys Hostel Room',
      date: '11 Oct 2026',
    ),
    OwnerBooking(
      id: 'RM1026',
      tenantName: 'Amit Joshi',
      propertyName: '1 BHK Apartment',
      date: '12 Oct 2026',
      status: 'Accepted',
    ),
  ];

  static final List<OwnerMessage> messages = [
    OwnerMessage(
      tenantName: 'Rahul Patel',
      propertyName: 'Furnished Single Room',
      messages: [
        'Hello, is this room available?',
        'Yes, it is available. Please check the booking section.',
      ],
    ),
    OwnerMessage(
      tenantName: 'Priya Shah',
      propertyName: 'Boys Hostel Room',
      messages: [
        'Can I visit the property tomorrow?',
      ],
    ),
  ];

  static String ownerName = 'Kinjal Solanki';
  static String ownerEmail = 'kinjal@example.com';
  static String ownerPhone = '9876543210';
  static String ownerCity = 'Rajkot, Gujarat';
}

class OwnerBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const OwnerBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: OwnerColors.primary,
      unselectedItemColor: OwnerColors.grey,
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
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
    );
  }
}
