import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'save_page.dart';
import 'profile_screen.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  // ============================================================
  // COLORS
  // ============================================================

  static const Color backgroundColor = Color(0xFFF7F5E9);

  static const Color cardColor = Color(0xFFFFFFFF);

  static const Color lightGreen = Color(0xFFE8EEDB);

  static const Color primaryGreen = Color(0xFF638B3D);

  static const Color darkGreen = Color(0xFF467238);

  static const Color textColor = Color(0xFF222222);

  static const Color greyColor = Color(0xFF777777);

  // ============================================================
  // SEARCH CONTROLLER
  // ============================================================

  final TextEditingController searchController = TextEditingController();

  // ============================================================
  // VARIABLES
  // ============================================================

  String searchText = "";

  String selectedLocation = "Rajkot";

  // ============================================================
  // LOCATION DATA
  // ============================================================

  final List<Map<String, dynamic>> locations = [
    {
      "name": "Rajkot",
      "area": "Kalawad Road",
      "properties": "25 Properties",
      "icon": Icons.location_city,
    },
    {
      "name": "Rajkot",
      "area": "150 Feet Ring Road",
      "properties": "18 Properties",
      "icon": Icons.location_city,
    },
    {
      "name": "Rajkot",
      "area": "University Road",
      "properties": "15 Properties",
      "icon": Icons.location_city,
    },
    {
      "name": "Rajkot",
      "area": "Mavdi",
      "properties": "12 Properties",
      "icon": Icons.location_city,
    },
    {
      "name": "Rajkot",
      "area": "Raiya Road",
      "properties": "10 Properties",
      "icon": Icons.location_city,
    },
  ];

  // ============================================================
  // INIT STATE
  // ============================================================

  @override
  void initState() {
    super.initState();

    searchController.addListener(() {
      setState(() {
        searchText = searchController.text.toLowerCase();
      });
    });
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  void navigateTo(BuildContext context, int index) {
    // HOME
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    }

    // LOCATION
    if (index == 1) {
      return;
    }

    // SAVED
    if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const SavePage(),
        ),
      );
    }

    // PROFILE
    if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileScreen(),
        ),
      );
    }
  }

  // ============================================================
  // FILTER LOCATIONS
  // ============================================================

  List<Map<String, dynamic>> get filteredLocations {
    if (searchText.isEmpty) {
      return locations;
    }

    return locations.where((location) {
      final String name =
          location["name"].toString().toLowerCase();

      final String area =
          location["area"].toString().toLowerCase();

      return name.contains(searchText) ||
          area.contains(searchText);
    }).toList();
  }

  // ============================================================
  // SELECT LOCATION
  // ============================================================

  void selectLocation(Map<String, dynamic> location) {
    setState(() {
      selectedLocation = location["area"].toString();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Selected ${location["area"]}",
        ),
      ),
    );
  }

  // ============================================================
  // CURRENT LOCATION
  // ============================================================

  void useCurrentLocation() {
    setState(() {
      selectedLocation = "Current Location";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Current location selected",
        ),
      ),
    );
  }

  // ============================================================
  // LOCATION CARD
  // ============================================================

  Widget locationCard(
    Map<String, dynamic> location,
  ) {
    final bool isSelected =
        selectedLocation == location["area"].toString();

    return GestureDetector(
      onTap: () {
        selectLocation(location);
      },

      child: Container(
        margin: const EdgeInsets.only(
          bottom: 12,
        ),

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: isSelected
              ? lightGreen
              : cardColor,

          borderRadius:
              BorderRadius.circular(15),

          border: Border.all(
            color: isSelected
                ? primaryGreen
                : Colors.black.withOpacity(0.08),

            width: isSelected ? 1.5 : 1,
          ),
        ),

        child: Row(
          children: [

            // ==================================================
            // LOCATION ICON
            // ==================================================

            Container(
              width: 48,
              height: 48,

              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius:
                    BorderRadius.circular(12),
              ),

              child: const Icon(
                Icons.location_on,
                color: darkGreen,
                size: 25,
              ),
            ),

            const SizedBox(width: 12),

            // ==================================================
            // LOCATION INFORMATION
            // ==================================================

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    location["area"].toString(),

                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight:
                          FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    location["name"].toString(),

                    style: const TextStyle(
                      fontSize: 12,
                      color: greyColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    location["properties"].toString(),

                    style: const TextStyle(
                      fontSize: 11,
                      color: darkGreen,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // SELECTED / ARROW
            // ==================================================

            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: primaryGreen,
                size: 23,
              )
            else
              const Icon(
                Icons.arrow_forward_ios,
                color: greyColor,
                size: 15,
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MAP VIEW
  // ============================================================

  Widget mapView() {
    return Container(
      width: double.infinity,
      height: 190,

      decoration: BoxDecoration(
        color: const Color(0xFFDCE3D1),

        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color: Colors.black.withOpacity(0.08),
        ),
      ),

      child: Stack(
        children: [

          // ==================================================
          // ROAD LINES
          // ==================================================

          Positioned(
            top: 45,
            left: -20,
            right: -20,

            child: Transform.rotate(
              angle: 0.08,

              child: Container(
                height: 10,
                color:
                    Colors.white.withOpacity(0.8),
              ),
            ),
          ),

          Positioned(
            top: 115,
            left: -20,
            right: -20,

            child: Transform.rotate(
              angle: -0.12,

              child: Container(
                height: 8,
                color:
                    Colors.white.withOpacity(0.8),
              ),
            ),
          ),

          Positioned(
            left: 75,
            top: -20,
            bottom: -20,

            child: Transform.rotate(
              angle: 0.18,

              child: Container(
                width: 8,
                color:
                    Colors.white.withOpacity(0.8),
              ),
            ),
          ),

          Positioned(
            right: 75,
            top: -20,
            bottom: -20,

            child: Transform.rotate(
              angle: -0.25,

              child: Container(
                width: 7,
                color:
                    Colors.white.withOpacity(0.8),
              ),
            ),
          ),

          // ==================================================
          // MAP LABEL
          // ==================================================

          const Positioned(
            top: 15,
            left: 18,

            child: Text(
              "Rajkot",

              style: TextStyle(
                fontSize: 14,
                fontWeight:
                    FontWeight.bold,
                color: darkGreen,
              ),
            ),
          ),

          // ==================================================
          // LOCATION MARKER
          // ==================================================

          Center(
            child: Container(
              width: 55,
              height: 55,

              decoration:
                  const BoxDecoration(
                color: primaryGreen,
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),

          // ==================================================
          // MAP TEXT
          // ==================================================

          const Positioned(
            bottom: 12,
            left: 0,
            right: 0,

            child: Center(
              child: Text(
                "Selected Location",

                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      FontWeight.w600,
                  color: darkGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> results =
        filteredLocations;

    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: backgroundColor,

        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },

          icon: const Icon(
            Icons.arrow_back,
            color: textColor,
          ),
        ),

        title: const Text(
          "Location",

          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16,
            5,
            16,
            20,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // =================================================
              // LOCATION TITLE
              // =================================================

              const Text(
                "Find properties near you",

                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                "Choose a location to explore properties",

                style: TextStyle(
                  fontSize: 13,
                  color: greyColor,
                ),
              ),

              const SizedBox(height: 18),

              // =================================================
              // SEARCH BAR
              // =================================================

              Container(
                height: 50,

                decoration: BoxDecoration(
                  color: cardColor,

                  borderRadius:
                      BorderRadius.circular(14),

                  border: Border.all(
                    color:
                        Colors.black.withOpacity(0.08),
                  ),
                ),

                child: TextField(
                  controller: searchController,

                  decoration: InputDecoration(
                    hintText:
                        "Search area or location...",

                    hintStyle:
                        const TextStyle(
                      fontSize: 13,
                      color: greyColor,
                    ),

                    prefixIcon:
                        const Icon(
                      Icons.search,
                      color: darkGreen,
                    ),

                    suffixIcon:
                        searchText.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  searchController
                                      .clear();
                                },

                                icon:
                                    const Icon(
                                  Icons.clear,
                                  color:
                                      greyColor,
                                ),
                              )
                            : null,

                    border:
                        InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // =================================================
              // CURRENT LOCATION BUTTON
              // =================================================

              GestureDetector(
                onTap: useCurrentLocation,

                child: Container(
                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: lightGreen,

                    borderRadius:
                        BorderRadius.circular(14),
                  ),

                  child: Row(
                    children: [

                      Container(
                        width: 42,
                        height: 42,

                        decoration:
                            const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.my_location,
                          color: darkGreen,
                          size: 21,
                        ),
                      ),

                      const SizedBox(width: 12),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            Text(
                              "Use Current Location",

                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    FontWeight.bold,
                                color: darkGreen,
                              ),
                            ),

                            SizedBox(height: 3),

                            Text(
                              "Find properties around you",

                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    greyColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 15,
                        color: darkGreen,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // =================================================
              // MAP
              // =================================================

              const Text(
                "Map",

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 10),

              mapView(),

              const SizedBox(height: 20),

              // =================================================
              // POPULAR LOCATIONS
              // =================================================

              const Text(
                "Popular Locations",

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 10),

              // =================================================
              // LOCATION LIST
              // =================================================

              if (results.isEmpty)

                Container(
                  height: 120,

                  alignment:
                      Alignment.center,

                  child: const Text(
                    "No location found",

                    style: TextStyle(
                      color: greyColor,
                      fontSize: 13,
                    ),
                  ),
                )

              else

                ListView.builder(
                  shrinkWrap: true,

                  physics:
                      const NeverScrollableScrollPhysics(),

                  itemCount: results.length,

                  itemBuilder:
                      (context, index) {

                    return locationCard(
                      results[index],
                    );
                  },
                ),
            ],
          ),
        ),
      ),

      // ========================================================
      // BOTTOM NAVIGATION BAR
      // ========================================================

      bottomNavigationBar:
          BottomNavigationBar(
        currentIndex: 1,

        type:
            BottomNavigationBarType.fixed,

        selectedItemColor:
            primaryGreen,

        unselectedItemColor:
            greyColor,

        onTap: (index) {
          navigateTo(
            context,
            index,
          );
        },

        items: const [

          // HOME
          BottomNavigationBarItem(
            icon: Icon(
              Icons.home_outlined,
            ),

            activeIcon: Icon(
              Icons.home,
            ),

            label: "Home",
          ),

          // LOCATION
          BottomNavigationBarItem(
            icon: Icon(
              Icons.location_on_outlined,
            ),

            activeIcon: Icon(
              Icons.location_on,
            ),

            label: "Location",
          ),

          // SAVED
          BottomNavigationBarItem(
            icon: Icon(
              Icons.bookmark_border,
            ),

            activeIcon: Icon(
              Icons.bookmark,
            ),

            label: "Saved",
          ),

          // PROFILE
          BottomNavigationBarItem(
            icon: Icon(
              Icons.person_outline,
            ),

            activeIcon: Icon(
              Icons.person,
            ),

            label: "Profile",
          ),
        ],
      ),
    );
  }
}