class BookingModel {
  final String id;
  final String tenantId;
  final String propertyId;
  final String ownerId;
  final String status;
  final DateTime? bookingDate;
  final DateTime? createdAt;

  final String tenantName;
  final String tenantEmail;
  final String tenantPhone;
  final String propertyName;
  final String location;
  final int price;
  final int members;
  final String duration;
  final String message;

  BookingModel({
    required this.id,
    required this.tenantId,
    required this.propertyId,
    required this.ownerId,
    required this.status,
    this.bookingDate,
    this.createdAt,
    this.tenantName = '',
    this.tenantEmail = '',
    this.tenantPhone = '',
    this.propertyName = '',
    this.location = '',
    this.price = 0,
    this.members = 1,
    this.duration = '1 Month',
    this.message = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'tenantId': tenantId,
      'propertyId': propertyId,
      'ownerId': ownerId,
      'status': status,
      'bookingDate': bookingDate,
      'createdAt': createdAt ?? DateTime.now(),
      'tenantName': tenantName,
      'tenantEmail': tenantEmail,
      'tenantPhone': tenantPhone,
      'propertyName': propertyName,
      'location': location,
      'price': price,
      'members': members,
      'duration': duration,
      'message': message,
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BookingModel(
      id: documentId,
      tenantId: map['tenantId'] ?? '',
      propertyId: map['propertyId'] ?? '',
      ownerId: map['ownerId'] ?? '',
      status: map['status'] ?? 'Pending',
      bookingDate: map['bookingDate']?.toDate(),
      createdAt: map['createdAt']?.toDate(),
      tenantName: map['tenantName'] ?? '',
      tenantEmail: map['tenantEmail'] ?? '',
      tenantPhone: map['tenantPhone'] ?? '',
      propertyName: map['propertyName'] ?? '',
      location: map['location'] ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      members: (map['members'] as num?)?.toInt() ?? 1,
      duration: map['duration'] ?? '1 Month',
      message: map['message'] ?? '',
    );
  }
}
