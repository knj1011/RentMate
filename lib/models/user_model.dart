class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String mobile;
  final String role;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.role,
    this.createdAt,
  });

  // Convert user data into a Firestore document
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'role': role,
      'createdAt': createdAt,
    };
  }

  // Convert Firestore document into a UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      mobile: map['mobile'] ?? '',
      role: map['role'] ?? 'tenant',
      createdAt: map['createdAt']?.toDate(),
    );
  }
}
