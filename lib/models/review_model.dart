class ReviewModel {
  final String id;
  final String userId;
  final String propertyId;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.propertyId,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  // Convert review into Firestore format
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'propertyId': propertyId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }

  // Convert Firestore document into ReviewModel
  factory ReviewModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ReviewModel(
      id: documentId,
      userId: map['userId'] ?? '',
      propertyId: map['propertyId'] ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      comment: map['comment'] ?? '',
      createdAt: map['createdAt']?.toDate(),
    );
  }
}
