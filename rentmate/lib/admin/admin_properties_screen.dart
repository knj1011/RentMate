import 'package:flutter/material.dart';

class AdminPropertiesScreen extends StatefulWidget {
  const AdminPropertiesScreen({super.key});

  @override
  State<AdminPropertiesScreen> createState() =>
      _AdminPropertiesScreenState();
}

class _AdminPropertiesScreenState
    extends State<AdminPropertiesScreen> {

  final List<Map<String, dynamic>> properties = [
    {
      "name": "Furnished Single Room",
      "location": "Rajkot",
      "price": "₹4,000/month",
      "owner": "Rahul Patel",
      "status": "Available",
    },
    {
      "name": "Boys Hostel Room",
      "location": "Kalawad Road, Rajkot",
      "price": "₹5,000/month",
      "owner": "Amit Joshi",
      "status": "Available",
    },
    {
      "name": "1 BHK Apartment",
      "location": "150 Feet Ring Road",
      "price": "₹8,500/month",
      "owner": "Neha Shah",
      "status": "Booked",
    },
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),

      appBar: AppBar(
        title: const Text("Manage Properties"),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: properties.length,
        itemBuilder: (context, index) {

          final property = properties[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.home,
                          color: Color(0xFF2E7D32),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          property["name"],
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == "delete") {
                            setState(() {
                              properties.removeAt(index);
                            });
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: "delete",
                            child: Text("Delete"),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Text(
                    property["location"],
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    property["price"],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "Owner: ${property["owner"]}",
                  ),

                  const SizedBox(height: 10),

                  Chip(
                    label: Text(property["status"]),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}