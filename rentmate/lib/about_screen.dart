import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF7F5E9);
    const Color primaryGreen = Color(0xFF638B3D);
    const Color darkGreen = Color(0xFF467238);
    const Color textColor = Color(0xFF202522);
    const Color greyText = Color(0xFF777777);

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          "About RentMate",
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Logo
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EEDB),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(Icons.home_work, color: primaryGreen, size: 50),
            ),

            const SizedBox(height: 18),

            const Text(
              "RentMate",
              style: TextStyle(
                color: darkGreen,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              "Find your perfect place to stay",
              style: TextStyle(color: greyText, fontSize: 14),
            ),

            const SizedBox(height: 25),

            // About card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFB8B29D)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "About RentMate",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 12),

                  Text(
                    "RentMate is a rental property application designed "
                    "to make finding and managing rental properties easier.",
                    style: TextStyle(
                      color: greyText,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),

                  SizedBox(height: 12),

                  Text(
                    "Users can explore rooms, PGs, flats and other rental "
                    "properties, view property details, save properties and "
                    "contact property owners.",
                    style: TextStyle(
                      color: greyText,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Features
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFB8B29D)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "What You Can Do",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  featureItem(
                    icon: Icons.search,
                    title: "Find Properties",
                    subtitle: "Search rooms, PGs, flats and rental properties.",
                    primaryGreen: primaryGreen,
                  ),

                  featureItem(
                    icon: Icons.bookmark_outline,
                    title: "Save Properties",
                    subtitle: "Save your favorite properties for later.",
                    primaryGreen: primaryGreen,
                  ),

                  featureItem(
                    icon: Icons.message_outlined,
                    title: "Contact Owners",
                    subtitle: "Contact property owners directly.",
                    primaryGreen: primaryGreen,
                  ),

                  featureItem(
                    icon: Icons.add_home_work_outlined,
                    title: "List Property",
                    subtitle: "Property owners can add and manage properties.",
                    primaryGreen: primaryGreen,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Version
            const Text(
              "Version 1.0.0",
              style: TextStyle(color: greyText, fontSize: 14),
            ),

            const SizedBox(height: 8),

            const Text(
              "© 2026 RentMate",
              style: TextStyle(color: greyText, fontSize: 13),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static Widget featureItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color primaryGreen,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFE8EEDB),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: primaryGreen, size: 23),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF202522),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF777777),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
