import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SavedService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? get _savedCollection {
    final userId = _userId;

    if (userId == null) return null;

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('savedProperties');
  }

  // SAVE PROPERTY
  Future<void> saveProperty(Map<String, dynamic> property) async {
    final collection = _savedCollection;

    if (collection == null) {
      throw Exception('Please login to save properties.');
    }

    final propertyId = property['id']?.toString() ?? '';

    if (propertyId.isEmpty) {
      throw Exception('Property ID is missing.');
    }

    await collection.doc(propertyId).set({
      'propertyId': propertyId,
      'name': property['name']?.toString() ?? '',
      'location': property['location']?.toString() ?? '',
      'price': property['price'] ?? 0,
      'type': property['type']?.toString() ?? '',
      'rating': property['rating']?.toString() ?? 'New',
      'description': property['description']?.toString() ?? '',
      'imageUrl': property['imageUrl']?.toString() ?? '',
      'ownerId': property['ownerId']?.toString() ?? '',
      'availability': property['availability']?.toString() ?? 'Available',
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  // REMOVE SAVED PROPERTY
  Future<void> removeSavedProperty(String propertyId) async {
    final collection = _savedCollection;

    if (collection == null) {
      throw Exception('Please login first.');
    }

    await collection.doc(propertyId).delete();
  }

  // CHECK WHETHER PROPERTY IS SAVED
  Stream<bool> isPropertySaved(String propertyId) {
    final collection = _savedCollection;

    if (collection == null) {
      return Stream<bool>.value(false);
    }

    return collection
        .doc(propertyId)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  // GET ALL SAVED PROPERTIES
  Stream<List<Map<String, dynamic>>> getSavedProperties() {
    final collection = _savedCollection;

    if (collection == null) {
      return Stream<List<Map<String, dynamic>>>.value([]);
    }

    return collection.snapshots().map((snapshot) {
      final properties = snapshot.docs.map((doc) {
        final data = doc.data();

        return {
          ...data,
          'id': doc.id,
          'name': data['name'] ?? '',
          'location': data['location'] ?? '',
          'price': data['price'] ?? 0,
          'type': data['type'] ?? '',
          'rating': data['rating'] ?? 'New',
          'description': data['description'] ?? '',
          'imageUrl': data['imageUrl'] ?? '',
          'ownerId': data['ownerId'] ?? '',
          'availability': data['availability'] ?? 'Available',
          'icon': _getPropertyIcon(data['type']?.toString() ?? ''),
        };
      }).toList();

      properties.sort((a, b) {
        final aDate = a['savedAt'];
        final bDate = b['savedAt'];

        final aTime = aDate is Timestamp ? aDate.toDate() : DateTime(2000);

        final bTime = bDate is Timestamp ? bDate.toDate() : DateTime(2000);

        return bTime.compareTo(aTime);
      });

      return properties;
    });
  }

  // PROPERTY ICON
  static dynamic _getPropertyIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pg':
        return const _PropertyIcons().apartment;
      case 'flat':
        return const _PropertyIcons().home;
      default:
        return const _PropertyIcons().bed;
    }
  }
}

// Keeps property icon placeholders available to the service.
class _PropertyIcons {
  const _PropertyIcons();

  _IconDataPlaceholder get apartment => const _IconDataPlaceholder(0);

  _IconDataPlaceholder get home => const _IconDataPlaceholder(1);

  _IconDataPlaceholder get bed => const _IconDataPlaceholder(2);
}

class _IconDataPlaceholder {
  final int value;

  const _IconDataPlaceholder(this.value);
}
