import 'package:flutter/material.dart';
import 'tenant_chat_screen.dart';

class TenantMessagesScreen extends StatelessWidget {
  final String ownerName;
  final String propertyName;

  const TenantMessagesScreen({
    super.key,
    required this.ownerName,
    required this.propertyName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),

      appBar: AppBar(
        title: const Text(
          "Messages",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 10),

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

              title: Text(
                ownerName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),

                child: Text(
                  "Property: $propertyName",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Color(0xFF2E7D32),
              ),

              onTap: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(
                    builder: (context) => TenantChatScreen(
                      ownerName: ownerName,
                      propertyName: propertyName,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
