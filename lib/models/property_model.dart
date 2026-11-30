class PropertyModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final int price;
  final String category;
  final String ownerId;
  final String imageUrl;
  final String availability;
  final DateTime? createdAt;

  PropertyModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.price,
    required this.category,
    required this.ownerId,
    required this.imageUrl,
    required this.availability,
    this.createdAt,
  });

  // Convert property data into Firestore format
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'price': price,
      'category': category,
      'ownerId': ownerId,
      'imageUrl': imageUrl,
      'availability': availability,
      'createdAt': createdAt,
    };
  }

  // Convert Firestore document into PropertyModel
  factory PropertyModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PropertyModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      category: map['category'] ?? '',
      ownerId: map['ownerId'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      availability: map['availability'] ?? 'Available',
      createdAt: map['createdAt']?.toDate(),
    );
  }
}
