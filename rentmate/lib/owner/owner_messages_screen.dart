import 'package:flutter/material.dart';
import 'owner_chat_screen.dart';

class OwnerMessagesScreen extends StatelessWidget {
  const OwnerMessagesScreen({super.key, required this.userName});

  final String userName;
  final List<Map<String, dynamic>> tenants = const [
    {
      "name": "Kinjal Solanki",
      "property": "Furnished Single Room",
      "lastMessage": "Is the room still available?",
      "time": "10:30 PM",
      "unread": true,
    },

    {
      "name": "Neha Patel",
      "property": "2 BHK Apartment",
      "lastMessage": "Can I visit the property?",
      "time": "9:15 PM",
      "unread": true,
    },

    {
      "name": "Rahul Shah",
      "property": "Student Room",
      "lastMessage": "Thank you.",
      "time": "Yesterday",
      "unread": false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),

      appBar: AppBar(
        title: const Text(
          "Tenant Messages",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        backgroundColor: const Color(0xFF2E7D32),

        foregroundColor: Colors.white,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(12),

        itemCount: tenants.length,

        itemBuilder: (context, index) {
          final tenant = tenants[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 10),

            elevation: 2,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),

            child: ListTile(
              contentPadding: const EdgeInsets.all(12),

              leading: const CircleAvatar(
                radius: 28,

                backgroundColor: Color(0xFFE8F5E9),

                child: Icon(Icons.person, color: Color(0xFF2E7D32)),
              ),

              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      tenant["name"],

                      style: TextStyle(
                        fontWeight: tenant["unread"]
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),

                  Text(
                    tenant["time"],

                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),

              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),

                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tenant["lastMessage"],

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: TextStyle(
                          fontWeight: tenant["unread"]
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),

                    if (tenant["unread"])
                      const CircleAvatar(
                        radius: 5,

                        backgroundColor: Color(0xFF2E7D32),
                      ),
                  ],
                ),
              ),

              trailing: const Icon(Icons.arrow_forward_ios, size: 16),

              onTap: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(
                    builder: (context) => OwnerChatScreen(
                      tenantName: tenant["name"],

                      propertyName: tenant["property"],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
