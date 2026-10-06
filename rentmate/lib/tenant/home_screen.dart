import 'package:flutter/material.dart';

import 'sidebar_screen.dart';
import 'notification_screen.dart';
import 'room_detail_screen.dart';
import 'location_screen.dart';
import 'profile_screen.dart';
import 'save_page.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userRole;

  const HomeScreen({
    super.key,
    this.userName = "User",
    this.userRole = "Tenant",
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ============================================================
  // COLORS
  // ============================================================

  static const Color backgroundColor = Color(0xFFF1F0DD);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color darkColor = Color(0xFF202522);
  static const Color greenColor = Color(0xFF405C4A);
  static const Color borderColor = Color(0xFF4D5A54);
  static const Color greyColor = Color(0xFF777777);

  // ============================================================
  // SEARCH
  // ============================================================

  final TextEditingController searchController =
      TextEditingController();

  String searchText = "";

  int selectedBottomIndex = 0;

  // ============================================================
  // PROPERTY DATA
  // ============================================================

  final List<Map<String, dynamic>> properties = [
    {
      "title": "Room for Boys",
      "location": "Rajkot",
      "category": "Room",
      "rent": "₹4,000/m",
      "rating": "4.7",
      "image":
          "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267"
          "?auto=format&fit=crop&w=700&q=80",
    },
    {
      "title": "PG for Girls",
      "location": "Rajkot",
      "category": "PG",
      "rent": "₹3,000/m",
      "rating": "4.9",
      "image":
          "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85"
          "?auto=format&fit=crop&w=700&q=80",
    },
    {
      "title": "1 BHK Flat",
      "location": "Rajkot",
      "category": "Flat",
      "rent": "₹8,000/m",
      "rating": "4.8",
      "image":
          "https://images.unsplash.com/photo-1560185008-b033106af5c3"
          "?auto=format&fit=crop&w=700&q=80",
    },
    {
      "title": "Student Room",
      "location": "Rajkot",
      "category": "Room",
      "rent": "₹3,500/m",
      "rating": "4.6",
      "image":
          "https://images.unsplash.com/photo-1555854877-bab0e564b8d5"
          "?auto=format&fit=crop&w=700&q=80",
    },
  ];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    searchController.addListener(() {
      setState(() {
        searchText =
            searchController.text.toLowerCase();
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
  // FILTER
  // ============================================================

  List<Map<String, dynamic>> get filteredProperties {
    if (searchText.isEmpty) {
      return properties;
    }

    return properties.where((property) {
      final title =
          property["title"].toString().toLowerCase();

      final location =
          property["location"].toString().toLowerCase();

      final category =
          property["category"].toString().toLowerCase();

      return title.contains(searchText) ||
          location.contains(searchText) ||
          category.contains(searchText);
    }).toList();
  }

  // ============================================================
  // SIDEBAR
  // ============================================================

  void openSidebar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const SidebarScreen(),
      ),
    );
  }

  // ============================================================
  // NOTIFICATION
  // ============================================================

  void openNotification() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const NotificationScreen(),
      ),
    );
  }

  // ============================================================
  // ROOM DETAILS
  // ============================================================

  void openRoomDetails(
    Map<String, dynamic> property,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RoomDetailScreen(
          roomName:
              property["title"].toString(),
          location:
              property["location"].toString(),
          price:
              property["rent"].toString(),
          rating:
              property["rating"].toString(),
          type:
              property["category"].toString(),
          image:
              property["image"].toString(),
        ),
      ),
    );
  }

  // ============================================================
  // LOCATION
  // ============================================================

  void openLocation() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const LocationScreen(),
      ),
    );
  }

  // ============================================================
  // PROFILE
  // ============================================================

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const ProfileScreen(),
      ),
    );
  }

  // ============================================================
  // SAVED
  // ============================================================

  void openSaved() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const SavePage(),
      ),
    );
  }

  // ============================================================
  // CATEGORY BUTTON
  // ============================================================

  Widget categoryButton({
    required IconData icon,
    required String title,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          searchController.text = title;
        },

        child: Container(
          height: 70,

          margin:
              const EdgeInsets.symmetric(
            horizontal: 4,
          ),

          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius:
                BorderRadius.circular(10),
            border: Border.all(
              color: borderColor,
              width: 1.5,
            ),
          ),

          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [
              Icon(
                icon,
                size: 28,
                color: greenColor,
              ),

              const SizedBox(height: 3),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight:
                      FontWeight.w600,
                  color: darkColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PROPERTY CARD
  // ============================================================

  Widget propertyCard(
    Map<String, dynamic> property,
  ) {
    return GestureDetector(
      onTap: () {
        openRoomDetails(property);
      },

      child: Container(
        height: 82,

        margin:
            const EdgeInsets.only(
          bottom: 10,
        ),

        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius:
              BorderRadius.circular(9),

          border: Border.all(
            color: const Color(0xFFB5B2A2),
            width: 1,
          ),
        ),

        child: Row(
          children: [
            // ==================================================
            // IMAGE
            // ==================================================

            ClipRRect(
              borderRadius:
                  const BorderRadius.only(
                topLeft:
                    Radius.circular(9),
                bottomLeft:
                    Radius.circular(9),
              ),

              child: Image.network(
                property["image"].toString(),

                width: 82,
                height: 82,

                fit: BoxFit.cover,

                errorBuilder: (
                  context,
                  error,
                  stackTrace,
                ) {
                  return Container(
                    width: 82,
                    height: 82,

                    color:
                        const Color(0xFFE5E3D5),

                    child: const Icon(
                      Icons.home_outlined,
                      size: 35,
                      color: greyColor,
                    ),
                  );
                },
              ),
            ),

            // ==================================================
            // INFORMATION
            // ==================================================

            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 7,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      property["title"]
                          .toString(),

                      maxLines: 1,

                      overflow:
                          TextOverflow.ellipsis,

                      style:
                          const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.bold,
                        color: darkColor,
                      ),
                    ),

                    Text(
                      property["location"]
                          .toString(),

                      style:
                          const TextStyle(
                        fontSize: 12,
                        fontWeight:
                            FontWeight.w500,
                        color: darkColor,
                      ),
                    ),

                    Text(
                      property["rent"]
                          .toString(),

                      style:
                          const TextStyle(
                        fontSize: 12,
                        fontWeight:
                            FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ==================================================
            // RATING
            // ==================================================

            Padding(
              padding:
                  const EdgeInsets.only(
                right: 7,
              ),

              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                crossAxisAlignment:
                    CrossAxisAlignment.end,

                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),

                    decoration:
                        BoxDecoration(
                      color: whiteColor,

                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black
                                  .withOpacity(
                            0.08,
                          ),
                          blurRadius: 3,
                        ),
                      ],
                    ),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 13,
                          color: Colors.orange,
                        ),

                        const SizedBox(
                          width: 2,
                        ),

                        Text(
                          property["rating"]
                              .toString(),

                          style:
                              const TextStyle(
                            fontSize: 12,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 9),

                  const Text(
                    "Detail",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight.w600,
                      color: greenColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  void bottomNavigationTap(
    int index,
  ) {
    setState(() {
      selectedBottomIndex = index;
    });

    // HOME
    if (index == 0) {
      return;
    }

    // LOCATION
    if (index == 1) {
      openLocation();
      return;
    }

    // SAVED
    if (index == 2) {
      openSaved();
      return;
    }

    // PROFILE
    if (index == 3) {
      openProfile();
      return;
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final results = filteredProperties;

    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // BODY
      // ========================================================

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
                  SingleChildScrollView(
                padding:
                    const EdgeInsets.fromLTRB(
                  12,
                  10,
                  12,
                  10,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    // =================================================
                    // TOP BAR
                    // =================================================

                    Row(
                      children: [
                        // MENU
                        GestureDetector(
                          onTap: openSidebar,

                          child:
                              const SizedBox(
                            width: 32,
                            height: 40,

                            child: Icon(
                              Icons.menu,
                              size: 25,
                              color:
                                  greenColor,
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        // LOGO
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              const Text(
                                "RentMate",
                                style:
                                    TextStyle(
                                  fontSize: 19,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  color:
                                      darkColor,
                                ),
                              ),

                              const Text(
                                "Room  &  PG Finder",
                                style:
                                    TextStyle(
                                  fontSize: 8,
                                  fontWeight:
                                      FontWeight
                                          .w500,
                                  color:
                                      darkColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // NOTIFICATION
                        GestureDetector(
                          onTap:
                              openNotification,

                          child:
                              const Icon(
                            Icons
                                .notifications_none,
                            size: 27,
                            color: darkColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // =================================================
                    // SEARCH BAR
                    // =================================================

                    Container(
                      height: 43,

                      decoration:
                          BoxDecoration(
                        color: whiteColor,

                        borderRadius:
                            BorderRadius
                                .circular(8),

                        border: Border.all(
                          color:
                              borderColor,
                          width: 1.5,
                        ),
                      ),

                      child: TextField(
                        controller:
                            searchController,

                        style:
                            const TextStyle(
                          fontSize: 11,
                        ),

                        decoration:
                            const InputDecoration(
                          prefixIcon:
                              Icon(
                            Icons.search,
                            size: 18,
                            color:
                                greyColor,
                          ),

                          hintText:
                              "Search Rooms,PGs,Flats...",

                          hintStyle:
                              TextStyle(
                            fontSize: 10,
                            color:
                                greyColor,
                          ),

                          border:
                              InputBorder.none,

                          contentPadding:
                              EdgeInsets
                                  .symmetric(
                            vertical: 13,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    // =================================================
                    // CATEGORIES
                    // =================================================

                    const Text(
                      "Categories",
                      style:
                          TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.bold,
                        color:
                            darkColor,
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Row(
                      children: [
                        categoryButton(
                          icon:
                              Icons.home_outlined,
                          title: "Room",
                        ),

                        categoryButton(
                          icon:
                              Icons.apartment,
                          title: "PG",
                        ),

                        categoryButton(
                          icon: Icons
                              .business_outlined,
                          title: "Flat",
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // =================================================
                    // FEATURED
                    // =================================================

                    const Text(
                      "Featured Properties",
                      style:
                          TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.bold,
                        color:
                            darkColor,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    // =================================================
                    // PROPERTY LIST
                    // =================================================

                    if (results.isEmpty)
                      Container(
                        height: 120,

                        alignment:
                            Alignment.center,

                        child:
                            const Text(
                          "No properties found",

                          style:
                              TextStyle(
                            color:
                                greyColor,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,

                        physics:
                            const NeverScrollableScrollPhysics(),

                        itemCount:
                            results.length,

                        itemBuilder:
                            (context, index) {
                          return propertyCard(
                            results[index],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ========================================================
      // BOTTOM NAVIGATION
      // ========================================================

      bottomNavigationBar:
          Container(
        decoration:
            BoxDecoration(
          color: whiteColor,

          border: Border(
            top: BorderSide(
              color: Colors.black
                  .withOpacity(0.15),
            ),
          ),
        ),

        child:
            BottomNavigationBar(
          currentIndex:
              selectedBottomIndex,

          onTap:
              bottomNavigationTap,

          type:
              BottomNavigationBarType
                  .fixed,

          backgroundColor:
              whiteColor,

          elevation: 0,

          selectedItemColor:
              Colors.black,

          unselectedItemColor:
              const Color(0xFF777777),

          selectedFontSize: 10,
          unselectedFontSize: 10,

          items: const [
            // HOME
            BottomNavigationBarItem(
              icon: Icon(
                Icons.home_outlined,
                size: 22,
              ),
              activeIcon: Icon(
                Icons.home,
                size: 22,
              ),
              label: "Home",
            ),

            // LOCATION
            BottomNavigationBarItem(
              icon: Icon(
                Icons.location_on_outlined,
                size: 22,
              ),
              activeIcon: Icon(
                Icons.location_on,
                size: 22,
              ),
              label: "Location",
            ),

            // SAVED
            BottomNavigationBarItem(
              icon: Icon(
                Icons.favorite_border,
                size: 22,
              ),
              activeIcon: Icon(
                Icons.favorite,
                size: 22,
              ),
              label: "Saved",
            ),

            // PROFILE
            BottomNavigationBarItem(
              icon: Icon(
                Icons.person_outline,
                size: 22,
              ),
              activeIcon: Icon(
                Icons.person,
                size: 22,
              ),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}