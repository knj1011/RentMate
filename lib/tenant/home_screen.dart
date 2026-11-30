import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/property_model.dart';
import '../services/property_service.dart';
import '../services/notification_service.dart';

import 'room_detail_screen.dart';
import 'location_screen.dart';
import 'saved_screen.dart';
import 'profile_screen.dart';
import 'notification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color green = Color(0xFF638B3D);
  static const Color background = Color(0xFFF7F5E9);

  final TextEditingController searchController = TextEditingController();
  final PropertyService propertyService = PropertyService();
  final NotificationService notificationService = NotificationService();

  final FirebaseAuth auth = FirebaseAuth.instance;

  String selectedCategory = 'All';
  String searchText = '';

  List<Map<String, dynamic>> getFilteredProperties(
    List<PropertyModel> firebaseProperties,
  ) {
    final properties = firebaseProperties
        .where((property) => property.availability.toLowerCase() == 'available')
        .map((property) {
          IconData propertyIcon;

          switch (property.category.toLowerCase()) {
            case 'pg':
              propertyIcon = Icons.apartment;
              break;
            case 'flat':
              propertyIcon = Icons.home;
              break;
            default:
              propertyIcon = Icons.bed;
          }

          return {
            'id': property.id,
            'name': property.title,
            'location': property.location,
            'price': property.price,
            'type': property.category,
            'rating': 'New',
            'icon': propertyIcon,
            'description': property.description,
            'imageUrl': property.imageUrl,
            'ownerId': property.ownerId,
            'availability': property.availability,
          };
        })
        .toList();

    return properties.where((property) {
      final name = property['name'].toString().toLowerCase();
      final location = property['location'].toString().toLowerCase();

      final matchesSearch =
          name.contains(searchText) || location.contains(searchText);

      final matchesCategory =
          selectedCategory == 'All' ||
          property['type'].toString().toLowerCase() ==
              selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget categoryButton(String category) {
    final selected = selectedCategory == category;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Text(category),
        selected: selected,
        selectedColor: green,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) {
          setState(() => selectedCategory = category);
        },
      ),
    );
  }

  // Notification bell with live unread count
  Widget notificationBell() {
    final userId = auth.currentUser?.uid;

    return StreamBuilder<int>(
      stream: userId == null
          ? null
          : notificationService.getUnreadCount(userId),
      builder: (context, snapshot) {
        final unreadCount = snapshot.data ?? 0;

        return IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            );
          },
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_outlined, color: green, size: 27),

              if (unreadCount > 0)
                Positioned(
                  right: -7,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        unreadCount > 99 ? '99+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget propertyCard(Map<String, dynamic> property) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RoomDetailScreen(property: property),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 90,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0DF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  property['icon'] as IconData,
                  color: green,
                  size: 45,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property['name'].toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      property['location'].toString(),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 18),
                        const SizedBox(width: 4),
                        Text('${property['rating']}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${property['price']}/month',
                      style: const TextStyle(
                        color: green,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RentMate',
              style: TextStyle(
                color: green,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Find your perfect home',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [notificationBell(), const SizedBox(width: 8)],
      ),
      body: StreamBuilder<List<PropertyModel>>(
        stream: propertyService.getProperties(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Failed to load properties.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: green));
          }

          final firebaseProperties = snapshot.data ?? [];
          final filteredProperties = getFilteredProperties(firebaseProperties);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Hello, Tenant! 👋',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text('Discover a place that feels like home.'),
              const SizedBox(height: 20),

              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchText = value.toLowerCase().trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search rooms, PGs, flats...',
                  prefixIcon: const Icon(Icons.search, color: green),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Categories',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    categoryButton('All'),
                    categoryButton('Room'),
                    categoryButton('PG'),
                    categoryButton('Flat'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available Properties',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${filteredProperties.length} found',
                    style: const TextStyle(color: green),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (filteredProperties.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No properties found.')),
                )
              else
                ...filteredProperties.map(propertyCard),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LocationScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavedScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            label: 'Location',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
