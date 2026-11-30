import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color backgroundColor = Color(0xFFF7F5E9);
const Color primaryGreen = Color(0xFF638B3D);
const Color darkGreen = Color(0xFF1B3A1F);
const Color lightGreen = Color(0xFFE8F5E9);

class AdminNotificationScreen extends StatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  State<AdminNotificationScreen> createState() =>
      _AdminNotificationScreenState();
}

class _AdminNotificationScreenState extends State<AdminNotificationScreen> {
  final CollectionReference<Map<String, dynamic>> notificationCollection =
      FirebaseFirestore.instance.collection('admin_notifications');
  // Read status: supports both old "read" and new "isRead" fields.
  bool isNotificationRead(Map<String, dynamic> data) {
    return data['isRead'] == true || data['read'] == true;
  }

  // Convert Firestore timestamp into readable time.
  String getTimeText(Map<String, dynamic> data) {
    final timestamp = data['createdAt'];

    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      final difference = DateTime.now().difference(date);

      if (difference.inSeconds < 60) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} minutes ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      }

      return '${date.day}/${date.month}/${date.year}';
    }

    return data['time']?.toString() ?? '';
  }

  // Select icon according to notification type/title.
  IconData getNotificationIcon(Map<String, dynamic> data) {
    final type = '${data['type'] ?? ''} ${data['title'] ?? ''}'.toLowerCase();

    if (type.contains('user') || type.contains('register')) {
      return Icons.person_add;
    } else if (type.contains('property') || type.contains('home')) {
      return Icons.home_work;
    } else if (type.contains('booking')) {
      return Icons.calendar_month;
    } else if (type.contains('message')) {
      return Icons.message;
    } else if (type.contains('review') || type.contains('feedback')) {
      return Icons.feedback;
    } else if (type.contains('approve') || type.contains('success')) {
      return Icons.check_circle;
    }

    return Icons.notifications;
  }

  // Mark one notification as read.
  Future<void> markAsRead(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    try {
      await notificationCollection.doc(document.id).update({'isRead': true});
    } catch (e) {
      showMessage('Unable to update notification: $e');
    }
  }

  // Mark all notifications as read.
  Future<void> markAllAsRead(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) async {
    try {
      final unreadDocuments = documents.where((document) {
        return !isNotificationRead(document.data());
      }).toList();

      if (unreadDocuments.isEmpty) {
        showMessage('All notifications are already read');
        return;
      }

      // Firestore batch supports a maximum of 500 operations.
      for (int i = 0; i < unreadDocuments.length; i += 500) {
        final batch = FirebaseFirestore.instance.batch();
        final end = (i + 500 < unreadDocuments.length)
            ? i + 500
            : unreadDocuments.length;

        for (int j = i; j < end; j++) {
          batch.update(unreadDocuments[j].reference, {'isRead': true});
        }

        await batch.commit();
      }

      showMessage('All notifications marked as read');
    } catch (e) {
      showMessage('Unable to mark notifications as read: $e');
    }
  }

  // Delete one notification.
  Future<void> deleteNotification(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    try {
      await notificationCollection.doc(document.id).delete();
      showMessage('Notification deleted');
    } catch (e) {
      showMessage('Unable to delete notification: $e');
    }
  }

  // Delete all notifications after confirmation.
  Future<void> clearAllNotifications(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Clear All Notifications',
            style: TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
          ),
          content: const Text(
            'Are you sure you want to delete all notifications?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryGreen),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Clear', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) return;

    try {
      for (int i = 0; i < documents.length; i += 500) {
        final batch = FirebaseFirestore.instance.batch();
        final end = (i + 500 < documents.length) ? i + 500 : documents.length;

        for (int j = i; j < end; j++) {
          batch.delete(documents[j].reference);
        }

        await batch.commit();
      }

      if (mounted) {
        showMessage('All notifications cleared');
      }
    } catch (e) {
      showMessage('Unable to clear notifications: $e');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  // Show notification details.
  Future<void> showNotificationDetails(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final notification = document.data();

    if (!isNotificationRead(notification)) {
      await markAsRead(document);
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  getNotificationIcon(notification),
                  color: primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  notification['title']?.toString() ?? 'Notification',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification['message']?.toString() ?? 'No message available',
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
              const SizedBox(height: 15),
              Text(
                getTimeText(notification),
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: notificationCollection.snapshots(),
            builder: (context, snapshot) {
              final documents = snapshot.data?.docs ?? [];

              if (documents.isEmpty) {
                return const SizedBox.shrink();
              }

              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  if (value == 'read') {
                    markAllAsRead(documents);
                  } else if (value == 'clear') {
                    clearAllNotifications(documents);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'read',
                    child: Row(
                      children: [
                        Icon(Icons.done_all, color: primaryGreen),
                        SizedBox(width: 10),
                        Text('Mark all as read'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red),
                        SizedBox(width: 10),
                        Text('Clear all'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: notificationCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error loading notifications:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryGreen),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          // Sort latest notifications first.
          documents.sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];

            final aDate = aTime is Timestamp
                ? aTime.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0);

            final bDate = bTime is Timestamp
                ? bTime.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0);

            return bDate.compareTo(aDate);
          });

          final unreadCount = documents.where((document) {
            return !isNotificationRead(document.data());
          }).length;

          return Column(
            children: [
              // SUMMARY HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_active,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Admin Notifications',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$unreadCount unread notifications',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // NOTIFICATION LIST
              Expanded(
                child: documents.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 5,
                        ),
                        itemCount: documents.length,
                        itemBuilder: (context, index) {
                          final document = documents[index];

                          return _buildNotificationCard(document);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final notification = document.data();
    final bool isRead = isNotificationRead(notification);

    return Dismissible(
      key: ValueKey(document.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  title: const Text('Delete Notification'),
                  content: const Text(
                    'Do you want to delete this notification?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                );
              },
            ) ??
            false;
      },
      onDismissed: (direction) {
        deleteNotification(document);
      },
      child: GestureDetector(
        onTap: () => showNotificationDetails(document),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isRead ? Colors.white : lightGreen,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead
                  ? Colors.grey.shade200
                  : primaryGreen.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ICON
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isRead ? Colors.grey.shade100 : Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  getNotificationIcon(notification),
                  color: primaryGreen,
                  size: 25,
                ),
              ),

              const SizedBox(width: 14),

              // TEXT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification['title']?.toString() ?? 'Notification',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isRead
                                  ? FontWeight.w600
                                  : FontWeight.bold,
                              color: darkGreen,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: primaryGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      notification['message']?.toString() ??
                          'No message available',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      getTimeText(notification),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // MORE BUTTON
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_vert, color: Colors.grey),
                onSelected: (value) {
                  if (value == 'read') {
                    markAsRead(document);
                  } else if (value == 'delete') {
                    deleteNotification(document);
                  }
                },
                itemBuilder: (context) => [
                  if (!isRead)
                    const PopupMenuItem(
                      value: 'read',
                      child: Row(
                        children: [
                          Icon(Icons.done, color: primaryGreen),
                          SizedBox(width: 8),
                          Text('Mark as read'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: const BoxDecoration(
              color: lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none,
              size: 65,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Notifications',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "You don't have any notifications yet.",
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
