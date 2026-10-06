import 'package:flutter/material.dart';

import 'saved_properties.dart';
import 'room_detail_screen.dart';
import 'home_screen.dart';
import 'location_screen.dart';
import 'profile_screen.dart';

class SavePage extends StatefulWidget {
  const SavePage({super.key});

  @override
  State<SavePage> createState() => _SavePageState();
}

class _SavePageState extends State<SavePage> {
  // ============================================================
  // COLORS
  // ============================================================

  static const Color backgroundColor = Color(0xFFF1F0DD);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color darkColor = Color(0xFF202522);
  static const Color greenColor = Color(0xFF405C4A);
  static const Color borderColor = Color(0xFFB5B2A2);
  static const Color greyColor = Color(0xFF777777);

  // ============================================================
  // OPEN ROOM DETAILS
  // ============================================================

  void openRoomDetails(SavedProperty property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoomDetailScreen(
          roomName: property.name,
          location: property.location,
          price: property.price,
          rating: property.rating,
          type: property.type,
          image: property.image,
        ),
      ),
    ).then((_) {
      // Refresh saved list when coming back
      setState(() {});
    });
  }

  // ============================================================
  // REMOVE SAVED PROPERTY
  // ============================================================

  void removeProperty(SavedProperty property) {
    setState(() {
      SavedProperties.remove(property);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Property removed from saved"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  void bottomNavigationTap(int index) {
    // HOME
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
      return;
    }

    // LOCATION
    if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LocationScreen(),
        ),
      );
      return;
    }

    // SAVED
    if (index == 2) {
      return;
    }

    // PROFILE
    if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileScreen(),
        ),
      );
      return;
    }
  }

  // ============================================================
  // PROPERTY CARD
  // ============================================================

  Widget propertyCard(SavedProperty property) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          openRoomDetails(property);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================================================
            // PROPERTY IMAGE
            // ==================================================

            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                  ),
                  child: Image.network(
                    property.image,
                    width: double.infinity,
                    height: 190,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 190,
                        color: const Color(0xFFE8E6D5),
                        child: const Icon(
                          Icons.home,
                          size: 60,
                          color: greenColor,
                        ),
                      );
                    },
                  ),
                ),

                // SAVED ICON
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    decoration: BoxDecoration(
                      color: whiteColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        removeProperty(property);
                      },
                    ),
                  ),
                ),
              ],
            ),

            // ==================================================
            // PROPERTY DETAILS
            // ==================================================

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAME
                  Text(
                    property.name,
                    style: const TextStyle(
                      color: darkColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // LOCATION
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: greyColor,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          property.location,
                          style: const TextStyle(
                            color: greyColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // PRICE + RATING
                  Row(
                    children: [
                      Text(
                        property.price,
                        style: const TextStyle(
                          color: greenColor,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Spacer(),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EEDB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              property.rating,
                              style: const TextStyle(
                                color: darkColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // TYPE
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F0DD),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      property.type,
                      style: const TextStyle(
                        color: greenColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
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
  // EMPTY SAVED PAGE
  // ============================================================

  Widget emptySavedPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EEDB),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border,
                size: 55,
                color: greenColor,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "No Saved Properties",
              style: TextStyle(
                color: darkColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Save properties you like and they will appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: greyColor,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: 180,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HomeScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: greenColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Find Properties",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final savedList = SavedProperties.items;

    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: darkColor,
          ),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
            );
          },
        ),

        title: const Text(
          "Saved Properties",
          style: TextStyle(
            color: darkColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: savedList.isEmpty
          ? emptySavedPage()
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                16,
                10,
                16,
                25,
              ),
              itemCount: savedList.length,
              itemBuilder: (context, index) {
                final property = savedList[index];

                return propertyCard(property);
              },
            ),

      // ========================================================
      // BOTTOM NAVIGATION
      // ========================================================

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,

        onTap: bottomNavigationTap,

        type: BottomNavigationBarType.fixed,

        backgroundColor: whiteColor,

        selectedItemColor: Colors.black,

        unselectedItemColor: Colors.grey,

        selectedFontSize: 11,

        unselectedFontSize: 11,

        elevation: 8,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Home",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            activeIcon: Icon(Icons.location_on),
            label: "Location",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: "Saved",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}