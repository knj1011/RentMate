import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/message_model.dart';

class MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'messages';

  Future<String?> sendMessage(MessageModel message) async {
    try {
      await _firestore.collection(_collection).add({
        ...message.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (e) {
      return 'Failed to send message: $e';
    }
  }

  // Real-time conversation in both directions.
  Stream<List<MessageModel>> getConversation(String user1Id, String user2Id) {
    final collection = _firestore.collection(_collection);

    List<MessageModel> sentMessages = [];
    List<MessageModel> receivedMessages = [];

    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? sentSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? receivedSub;

    late StreamController<List<MessageModel>> controller;

    void emitMessages() {
      final messages = [...sentMessages, ...receivedMessages];

      messages.sort((a, b) {
        return (a.createdAt ?? DateTime(2000)).compareTo(
          b.createdAt ?? DateTime(2000),
        );
      });

      if (!controller.isClosed) {
        controller.add(messages);
      }
    }

    controller = StreamController<List<MessageModel>>(
      onListen: () {
        // Messages sent by user1 to user2.
        sentSub = collection
            .where('senderId', isEqualTo: user1Id)
            .where('receiverId', isEqualTo: user2Id)
            .snapshots()
            .listen((snapshot) {
              sentMessages = snapshot.docs
                  .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
                  .toList();
              emitMessages();
            }, onError: controller.addError);

        // Messages sent by user2 to user1.
        receivedSub = collection
            .where('senderId', isEqualTo: user2Id)
            .where('receiverId', isEqualTo: user1Id)
            .snapshots()
            .listen((snapshot) {
              receivedMessages = snapshot.docs
                  .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
                  .toList();
              emitMessages();
            }, onError: controller.addError);
      },
      onCancel: () async {
        await sentSub?.cancel();
        await receivedSub?.cancel();
      },
    );

    return controller.stream;
  }

  // Messages received by the logged-in user.
  Stream<List<MessageModel>> getReceivedMessages(String userId) {
    return _firestore
        .collection(_collection)
        .where('receiverId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final messages = snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
              .toList();

          messages.sort((a, b) {
            return (b.createdAt ?? DateTime(2000)).compareTo(
              a.createdAt ?? DateTime(2000),
            );
          });

          return messages;
        });
  }

  Future<String?> markAsRead(String messageId) async {
    try {
      await _firestore.collection(_collection).doc(messageId).update({
        'isRead': true,
      });
      return null;
    } catch (e) {
      return 'Failed to update message: $e';
    }
  }
}
