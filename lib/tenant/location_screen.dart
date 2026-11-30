import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_screen.dart';
import 'saved_screen.dart';
import 'profile_screen.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  static const Color backgroundColor = Color(0xFFF7F5E9);
  static const Color cardColor = Colors.white;
  static const Color lightGreen = Color(0xFFE8EEDB);
  static const Color primaryGreen = Color(0xFF638B3D);
  static const Color darkGreen = Color(0xFF467238);
  static const Color textColor = Color(0xFF222222);
  static const Color greyColor = Color(0xFF777777);

  final TextEditingController searchController = TextEditingController();

  String searchText = '';
  String selectedLocation = 'Kalawad Road';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Available locations
  final List<Map<String, dynamic>> locations = [
    {'name': 'Rajkot', 'area': 'Kalawad Road', 'icon': Icons.location_city},
    {
      'name': 'Rajkot',
      'area': '150 Feet Ring Road',
      'icon': Icons.location_city,
    },
    {'name': 'Rajkot', 'area': 'University Road', 'icon': Icons.school},
    {'name': 'Rajkot', 'area': 'Mavdi', 'icon': Icons.home_work},
    {'name': 'Rajkot', 'area': 'Raiya Road', 'icon': Icons.apartment},
  ];

  @override
  void initState() {
    super.initState();

    searchController.addListener(() {
      if (!mounted) return;

      setState(() {
        searchText = searchController.text.toLowerCase().trim();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Filter locations
  List<Map<String, dynamic>> get filteredLocations {
    if (searchText.isEmpty) {
      return locations;
    }

    return locations.where((location) {
      final String name = location['name'].toString().toLowerCase();

      final String area = location['area'].toString().toLowerCase();

      return name.contains(searchText) || area.contains(searchText);
    }).toList();
  }

  // Get live property count for an area
  int getPropertyCount(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> properties,
    String area,
  ) {
    return properties.where((property) {
      final data = property.data();

      final String location = (data['location'] ?? '').toString().toLowerCase();

      return location.contains(area.toLowerCase());
    }).length;
  }

  // Bottom navigation
  void navigateTo(int index) {
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (index == 1) {
      return;
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SavedScreen()),
      );
    } else if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      );
    }
  }

  // Select location
  void selectLocation(Map<String, dynamic> location) {
    setState(() {
      selectedLocation = location['area'].toString();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected ${location['area']}, ${location['name']}'),
        backgroundColor: darkGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Location card
  Widget locationCard(Map<String, dynamic> location, int propertyCount) {
    final bool isSelected = selectedLocation == location['area'].toString();

    return InkWell(
      onTap: () => selectLocation(location),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? lightGreen : cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? primaryGreen
                : Colors.black.withValues(alpha: 0.08),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                location['icon'] as IconData,
                color: darkGreen,
                size: 26,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location['area'].toString(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: greyColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        location['name'].toString(),
                        style: const TextStyle(fontSize: 12, color: greyColor),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '$propertyCount Properties',
                    style: const TextStyle(
                      fontSize: 12,
                      color: darkGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              isSelected ? Icons.check_circle : Icons.arrow_forward_ios,
              color: isSelected ? primaryGreen : greyColor,
              size: isSelected ? 23 : 16,
            ),
          ],
        ),
      ),
    );
  }

  // Loading UI
  Widget loadingWidget() {
    return const Padding(
      padding: EdgeInsets.all(40),
      child: Center(child: CircularProgressIndicator(color: primaryGreen)),
    );
  }

  // Empty UI
  Widget emptyWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        children: [
          Icon(Icons.location_off_outlined, size: 42, color: greyColor),
          SizedBox(height: 10),
          Text(
            'No location found',
            style: TextStyle(
              fontSize: 14,
              color: greyColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try searching for another area.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: greyColor),
          ),
        ],
      ),
    );
  }

  // Error UI
  Widget errorWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          const Text(
            'Unable to load properties',
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 6),
          const Text(
            'Please check your internet connection and Firebase permissions.',
            textAlign: TextAlign.center,
            style: TextStyle(color: greyColor, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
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
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: textColor),
        ),
        title: const Text(
          'Location',
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _firestore.collection('properties').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: errorWidget(),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return loadingWidget();
            }

            final properties = snapshot.data?.docs ?? [];

            final results = filteredLocations;

            return LayoutBuilder(
              builder: (context, constraints) {
                final double horizontalPadding = constraints.maxWidth > 600
                    ? 32
                    : 16;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8,
                        horizontalPadding,
                        20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Find properties near you',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),

                          const SizedBox(height: 7),

                          const Text(
                            'Choose a location to explore properties',
                            style: TextStyle(fontSize: 13, color: greyColor),
                          ),

                          const SizedBox(height: 20),

                          // Search bar
                          Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.08),
                              ),
                            ),
                            child: TextField(
                              controller: searchController,
                              decoration: InputDecoration(
                                hintText: 'Search area or location...',
                                hintStyle: const TextStyle(
                                  fontSize: 13,
                                  color: greyColor,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: darkGreen,
                                ),
                                suffixIcon: searchText.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          searchController.clear();
                                        },
                                        icon: const Icon(
                                          Icons.clear,
                                          color: greyColor,
                                        ),
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Popular Locations',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              Text(
                                '${results.length} areas',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: greyColor,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          if (results.isEmpty)
                            emptyWidget()
                          else
                            ...results.map((location) {
                              final int count = getPropertyCount(
                                properties,
                                location['area'].toString(),
                              );

                              return locationCard(location, count);
                            }),

                          const SizedBox(height: 12),

                          // Selected location information
                          if (selectedLocation.isNotEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: lightGreen,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline,
                                    color: darkGreen,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Selected Area: $selectedLocation',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: darkGreen,
                                      ),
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
              },
            );
          },
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryGreen,
        unselectedItemColor: greyColor,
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
            icon: Icon(Icons.location_on_outlined),
            activeIcon: Icon(Icons.location_on),
            label: 'Location',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border),
            activeIcon: Icon(Icons.bookmark),
            label: 'Saved',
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
