
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'notifications';

  // Create notification for tenant
  Future<String?> createNotification({
    required String receiverId,
    required String title,
    required String message,
    required String bookingId,
  }) async {
    try {
      await _firestore.collection(_collection).add({
        'receiverId': receiverId,
        'title': title,
        'message': message,
        'bookingId': bookingId,
        'type': 'booking',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      return 'Failed to create notification: $e';
    }
  }

  // Get notifications for a particular user
  Stream<List<NotificationModel>> getNotifications(String userId) {
    return _firestore
        .collection(_collection)
        .where('receiverId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final notifications = snapshot.docs.map((doc) {
            return NotificationModel.fromMap(doc.data(), doc.id);
          }).toList();

          notifications.sort((a, b) {
            return (b.createdAt ?? DateTime(2000))
                .compareTo(a.createdAt ?? DateTime(2000));
          });

          return notifications;
        });
  }

  // Count unread notifications
  Stream<int> getUnreadCount(String userId) {
    return _firestore
        .collection(_collection)
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Mark notification as read
  Future<String?> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(notificationId)
          .update({'isRead': true});

      return null;
    } catch (e) {
      return 'Failed to mark notification as read: $e';
    }
  }

  // Mark all notifications as read
  Future<String?> markAllAsRead(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
      return null;
    } catch (e) {
      return 'Failed to update notifications: $e';
    }
  }
}
