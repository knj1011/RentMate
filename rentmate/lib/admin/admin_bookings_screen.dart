import 'package:flutter/material.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() =>
      _AdminBookingsScreenState();
}

class _AdminBookingsScreenState
    extends State<AdminBookingsScreen> {

  final List<Map<String, dynamic>> bookings = [
    {
      "tenant": "Kinjal Solanki",
      "property": "Furnished Single Room",
      "date": "06 Oct 2026",
      "status": "Pending",
    },
    {
      "tenant": "Neha Shah",
      "property": "1 BHK Apartment",
      "date": "05 Oct 2026",
      "status": "Approved",
    },
    {
      "tenant": "Rahul Mehta",
      "property": "Student Room",
      "date": "04 Oct 2026",
      "status": "Rejected",
    },
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),

      appBar: AppBar(
        title: const Text("Manage Bookings"),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {

          final booking = bookings[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Text(
                    booking["property"],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Tenant: ${booking["tenant"]}",
                  ),

                  Text(
                    "Date: ${booking["date"]}",
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [

                      Chip(
                        label: Text(
                          booking["status"],
                        ),
                      ),

                      const Spacer(),

                      if (booking["status"] == "Pending")
                        Row(
                          children: [

                            IconButton(
                              icon: const Icon(
                                Icons.check,
                                color: Colors.green,
                              ),
                              onPressed: () {
                                setState(() {
                                  bookings[index]["status"] =
                                      "Approved";
                                });
                              },
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                setState(() {
                                  bookings[index]["status"] =
                                      "Rejected";
                                });
                              },
                            ),
                          ],
                        ),
                    ],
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