import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/property_model.dart';

class PropertyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'properties';

  // Add property using PropertyModel
  Future<String?> addProperty(PropertyModel property) async {
    try {
      await _firestore.collection(_collection).add(property.toMap());
      return null;
    } catch (e) {
      return 'Failed to add property: $e';
    }
  }

  // Add property using a Map
  Future<String?> addPropertyData(Map<String, dynamic> propertyData) async {
    try {
      await _firestore.collection(_collection).add({
        ...propertyData,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      return 'Failed to add property: $e';
    }
  }

  // Get all properties
  Stream<List<PropertyModel>> getProperties() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return PropertyModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get properties of a specific owner
  Stream<List<PropertyModel>> getOwnerProperties(String ownerId) {
    return _firestore
        .collection(_collection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return PropertyModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  // Update property
  Future<String?> updateProperty(
    String propertyId,
    PropertyModel property,
  ) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(propertyId)
          .update(property.toMap());

      return null;
    } catch (e) {
      return 'Failed to update property: $e';
    }
  }

  // Delete property
  Future<String?> deleteProperty(String propertyId) async {
    try {
      await _firestore.collection(_collection).doc(propertyId).delete();
      return null;
    } catch (e) {
      return 'Failed to delete property: $e';
    }
  }
}
