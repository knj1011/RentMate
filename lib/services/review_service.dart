import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection('reviews');

  // Convert Firestore date into DateTime for sorting.
  DateTime _getDate(Map<String, dynamic> data) {
    final createdAt = data['createdAt'];

    if (createdAt is Timestamp) {
      return createdAt.toDate();
    }

    if (createdAt is DateTime) {
      return createdAt;
    }

    return DateTime(2000);
  }

  // Get all reviews from Firestore in real time.
  Stream<List<Map<String, dynamic>>> getReviews() {
    return _reviews.snapshots().map((snapshot) {
      final List<Map<String, dynamic>> result = snapshot.docs.map((doc) {
        return <String, dynamic>{...doc.data(), 'id': doc.id};
      }).toList();

      // Latest reviews first.
      result.sort((a, b) {
        return _getDate(b).compareTo(_getDate(a));
      });

      return result;
    });
  }

  // Add new review to Firestore.
  Future<void> addReview({
    required String name,
    required String email,
    required int rating,
    required String review,
    required String property,
    required String category,
    required String experience,
    required int experienceRating,
    required bool recommendRentMate,
    required bool allowContact,
    required DateTime visitDate,
  }) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login before submitting a review.');
    }

    // Get logged-in user's role.
    final userDocument = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    final userData = userDocument.data() ?? {};
    final String role = (userData['role'] ?? 'tenant').toString();

    const List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final String formattedDate =
        '${visitDate.day} ${months[visitDate.month - 1]} ${visitDate.year}';

    // Save review.
    await _reviews.add({
      'userId': user.uid,
      'userName': name,
      'name': name,
      'email': email,
      'role': role,
      'rating': rating,
      'review': review,
      'property': property,
      'propertyName': property,
      'category': category,
      'experience': experience,
      'experienceRating': experienceRating,
      'recommendRentMate': recommendRentMate,
      'allowContact': allowContact,
      'date': formattedDate,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
