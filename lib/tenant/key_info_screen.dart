
import 'package:flutter/material.dart';

class KeyInfoScreen extends StatelessWidget {
  final Map<String, dynamic> property;

  const KeyInfoScreen({super.key, required this.property});

  static const Color green = Color(0xFF638B3D);

  Widget infoTile(IconData icon, String title, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: green, size: 28),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5E9),
      appBar: AppBar(
        title: const Text('Key Information'),
        backgroundColor: const Color(0xFFF7F5E9),
        foregroundColor: green,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            property['name'],
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          infoTile(Icons.location_on, 'Location', property['location']),
          infoTile(Icons.currency_rupee, 'Monthly Rent',
              '₹${property['price']}'),
          infoTile(Icons.star, 'Rating', '${property['rating']} / 5'),
          infoTile(Icons.home, 'Property Type', property['type']),
          infoTile(Icons.event_available, 'Availability', 'Available'),
          infoTile(Icons.bed, 'Furnishing', 'Basic furnishing'),
          infoTile(Icons.water_drop, 'Water Supply', 'Available'),
          infoTile(Icons.wifi, 'Internet', 'Check with owner'),
          infoTile(Icons.security, 'Security', 'Confirm during visit'),
          const SizedBox(height: 16),
          const Text(
            'Important Note',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'This is sample property information for the static RentMate '
            'application. Confirm the rent, deposit, rules, and facilities '
            'with the owner before making a real agreement.',
            style: TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}
