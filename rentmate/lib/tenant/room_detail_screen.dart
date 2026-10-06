import 'package:flutter/material.dart';

import 'saved_properties.dart';
import 'key_info_screen.dart';
import 'tenant_messages_screen.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomName;
  final String location;
  final String price;
  final String rating;
  final String type;
  final String image;

  // Owner details
  final String ownerName;
  final String ownerMobile;

  const RoomDetailScreen({
    super.key,
    this.roomName = "Furnished Single Room",
    this.location = "Rajkot",
    this.price = "₹4,000/month",
    this.rating = "4.7",
    this.type = "Room",
    this.image = "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267",

    // Default owner details
    this.ownerName = "Rahul Patel",
    this.ownerMobile = "9876543210",
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  // ---------------------------------------------------------
  // CURRENT PROPERTY
  // ---------------------------------------------------------

  SavedProperty get currentProperty {
    return SavedProperty(
      name: widget.roomName,
      location: widget.location,
      price: widget.price,
      rating: widget.rating,
      image: widget.image,
      type: widget.type,
    );
  }

  // ---------------------------------------------------------
  // CHECK WHETHER PROPERTY IS SAVED
  // ---------------------------------------------------------

  bool get isSaved {
    return SavedProperties.contains(currentProperty);
  }

  // ---------------------------------------------------------
  // SAVE / REMOVE PROPERTY
  // ---------------------------------------------------------

  void toggleSaveProperty() {
    final wasSaved = isSaved;

    setState(() {
      if (wasSaved) {
        SavedProperties.remove(currentProperty);
      } else {
        SavedProperties.add(currentProperty);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasSaved
              ? "Property removed from saved"
              : "Property saved successfully",
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ---------------------------------------------------------
  // CALL OWNER
  // ---------------------------------------------------------

  void callOwner() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF7F5E9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            "Owner Details",
            style: TextStyle(
              color: Color(0xFF202522),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // OWNER NAME
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    color: Color(0xFF638B3D),
                    size: 24,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      widget.ownerName,
                      style: const TextStyle(
                        color: Color(0xFF202522),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // OWNER MOBILE
              Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    color: Color(0xFF638B3D),
                    size: 24,
                  ),

                  const SizedBox(width: 10),

                  Text(
                    widget.ownerMobile,
                    style: const TextStyle(
                      color: Color(0xFF202522),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Close",
                style: TextStyle(
                  color: Color(0xFF638B3D),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------
  // MESSAGE OWNER
  // ---------------------------------------------------------
  void messageOwner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TenantMessagesScreen(
          ownerName: widget.ownerName,
          propertyName: widget.roomName,
        ),
      ),
    );
  }
  // ---------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF7F5E9);
    const cardColor = Color(0xFFF4F0E7);
    const green = Color(0xFF638B3D);
    const darkGreen = Color(0xFF467238);
    const dark = Color(0xFF202522);
    const border = Color(0xFFB8B29D);
    const grey = Color(0xFF777777);

    return Scaffold(
      backgroundColor: background,

      // =====================================================
      // APP BAR
      // =====================================================
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,

        centerTitle: false,

        title: const Text(
          "Room Details",
          style: TextStyle(
            color: dark,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(color: dark),

        actions: [
          IconButton(
            onPressed: toggleSaveProperty,

            icon: Icon(
              isSaved ? Icons.bookmark : Icons.bookmark_border,

              color: green,
              size: 28,
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),

      // =====================================================
      // BODY
      // =====================================================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // =================================================
            // PROPERTY IMAGE
            // =================================================
            ClipRRect(
              borderRadius: BorderRadius.circular(18),

              child: Image.network(
                widget.image,

                height: 220,

                width: double.infinity,

                fit: BoxFit.cover,

                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 220,
                    width: double.infinity,

                    color: cardColor,

                    child: const Icon(Icons.home, size: 70, color: green),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            // =================================================
            // PROPERTY TYPE
            // =================================================
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

              decoration: BoxDecoration(
                color: green.withOpacity(0.15),

                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                widget.type,

                style: const TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // =================================================
            // PROPERTY NAME
            // =================================================
            Text(
              widget.roomName,

              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 8),

            // =================================================
            // LOCATION
            // =================================================
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 20, color: grey),

                const SizedBox(width: 5),

                Expanded(
                  child: Text(
                    widget.location,

                    style: const TextStyle(fontSize: 15, color: grey),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // =================================================
            // RATING
            // =================================================
            Row(
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 20),

                const SizedBox(width: 5),

                Text(
                  widget.rating,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),

                const SizedBox(width: 5),

                const Text("Rating", style: TextStyle(color: grey)),
              ],
            ),

            const SizedBox(height: 14),

            // =================================================
            // PRICE
            // =================================================
            Row(
              children: [
                const Icon(Icons.currency_rupee, color: green, size: 25),

                Text(
                  widget.price,

                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // =================================================
            // ALL ABOUT THIS ROOM
            // =================================================
            const Text(
              "All about this room",

              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 12),

            // =================================================
            // DETAILS CARD
            // =================================================
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: cardColor,

                borderRadius: BorderRadius.circular(16),

                border: Border.all(color: border),
              ),

              child: Column(
                children: [
                  _detailRow(
                    Icons.home_outlined,
                    "Property Type",
                    widget.type,
                    green,
                    dark,
                  ),

                  const Divider(),

                  _detailRow(
                    Icons.location_on_outlined,
                    "Location",
                    widget.location,
                    green,
                    dark,
                  ),

                  const Divider(),

                  _detailRow(
                    Icons.payments_outlined,
                    "Monthly Rent",
                    widget.price,
                    green,
                    dark,
                  ),

                  const Divider(),

                  _detailRow(
                    Icons.star_outline,
                    "Rating",
                    widget.rating,
                    green,
                    dark,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // =================================================
            // KEY INFORMATION
            // =================================================
            InkWell(
              onTap: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(
                    builder: (context) => const KeyInfoScreen(),
                  ),
                );
              },

              borderRadius: BorderRadius.circular(16),

              child: Container(
                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: cardColor,

                  borderRadius: BorderRadius.circular(16),

                  border: Border.all(color: border),
                ),

                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: green, size: 25),

                    SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        "Key Information",

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: dark,
                        ),
                      ),
                    ),

                    Icon(Icons.arrow_forward_ios, size: 17, color: grey),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            // =================================================
            // CALL + MESSAGE BUTTONS
            // =================================================
            Row(
              children: [
                // =============================================
                // CALL BUTTON
                // =============================================
                Expanded(
                  child: SizedBox(
                    height: 52,

                    child: ElevatedButton.icon(
                      onPressed: callOwner,

                      icon: const Icon(Icons.call, color: Colors.white),

                      label: const Text(
                        "Call",

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: darkGreen,

                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // =============================================
                // MESSAGE BUTTON
                // =============================================
                Expanded(
                  child: SizedBox(
                    height: 52,

                    child: ElevatedButton.icon(
                      onPressed: messageOwner,

                      icon: const Icon(
                        Icons.message_outlined,
                        color: darkGreen,
                      ),

                      label: const Text(
                        "Message",

                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,

                        elevation: 0,

                        side: const BorderSide(color: darkGreen, width: 1.5),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // =================================================
            // SAVE PROPERTY BUTTON
            // =================================================
            SizedBox(
              width: double.infinity,

              height: 52,

              child: ElevatedButton.icon(
                onPressed: toggleSaveProperty,

                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,

                  color: Colors.white,
                ),

                label: Text(
                  isSaved ? "Remove from Saved" : "Save Property",

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: green,

                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // DETAIL ROW
  // =========================================================

  Widget _detailRow(
    IconData icon,
    String title,
    String value,
    Color green,
    Color dark,
  ) {
    return Row(
      children: [
        Icon(icon, color: green, size: 24),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            title,

            style: const TextStyle(color: Color(0xFF777777), fontSize: 14),
          ),
        ),

        Text(
          value,

          style: TextStyle(
            color: dark,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
