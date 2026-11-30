
class NotificationModel {
  final String id;
  final String receiverId;
  final String title;
  final String message;
  final String bookingId;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  NotificationModel({
    required this.id,
    required this.receiverId,
    required this.title,
    required this.message,
    required this.bookingId,
    this.type = 'booking',
    this.isRead = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'receiverId': receiverId,
      'title': title,
      'message': message,
      'bookingId': bookingId,
      'type': type,
      'isRead': isRead,
      'createdAt': createdAt,
    };
  }

  factory NotificationModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return NotificationModel(
      id: documentId,
      receiverId: map['receiverId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      bookingId: map['bookingId'] ?? '',
      type: map['type'] ?? 'booking',
      isRead: map['isRead'] ?? false,
      createdAt: map['createdAt']?.toDate(),
    );
  }
}
