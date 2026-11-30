import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/message_model.dart';
import '../services/message_service.dart';
import 'owner_chat_screen.dart';

class OwnerMessagesScreen extends StatelessWidget {
  final String userName;

  const OwnerMessagesScreen({super.key, required this.userName});

  static const Color green = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    final ownerId = FirebaseAuth.instance.currentUser?.uid;

    if (ownerId == null) {
      return const Scaffold(body: Center(child: Text('Please login first.')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: const Text('Messages'),
      ),
      body: StreamBuilder<List<MessageModel>>(
        stream: MessageService().getReceivedMessages(ownerId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load messages. Please try again.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allMessages = snapshot.data ?? [];

          if (allMessages.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 55, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'No messages yet',
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Tenant messages will appear here.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Keep only the latest message from each tenant.
          final Map<String, MessageModel> latestByTenant = {};

          for (final message in allMessages) {
            final tenantId = message.senderId;

            if (tenantId.isEmpty) continue;

            final previous = latestByTenant[tenantId];

            if (previous == null ||
                (message.createdAt ?? DateTime(2000)).isAfter(
                  previous.createdAt ?? DateTime(2000),
                )) {
              latestByTenant[tenantId] = message;
            }
          }

          final conversations = latestByTenant.values.toList()
            ..sort(
              (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
                a.createdAt ?? DateTime(2000),
              ),
            );

          return ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: conversations.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final message = conversations[index];
              final tenantId = message.senderId;

              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(tenantId)
                    .get(),
                builder: (context, userSnapshot) {
                  final tenantData = userSnapshot.data?.data();
                  final tenantName =
                      tenantData?['name']?.toString() ??
                      tenantData?['userName']?.toString() ??
                      'Tenant';

                  final unreadCount = allMessages
                      .where((m) => m.senderId == tenantId && !m.isRead)
                      .length;

                  return Card(
                    color: Colors.white,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: const CircleAvatar(
                        radius: 25,
                        backgroundColor: Color(0xFFE8F5E9),
                        child: Icon(Icons.person, color: green),
                      ),
                      title: Text(
                        tenantName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          message.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                      trailing: unreadCount > 0
                          ? CircleAvatar(
                              radius: 12,
                              backgroundColor: green,
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            )
                          : const Icon(Icons.chevron_right, color: Colors.grey),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OwnerChatScreen(
                              tenantId: tenantId,
                              tenantName: tenantName,
                              propertyName: 'RentMate Chat',
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
