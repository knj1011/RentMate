import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'bookings';

  // Create a booking
  Future<String?> createBooking(BookingModel booking) async {
    try {
      await _firestore.collection(_collection).add({
        ...booking.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      return 'Failed to create booking: $e';
    }
  }

  // Get bookings for a tenant
  Stream<List<BookingModel>> getTenantBookings(String tenantId) {
    return _firestore
        .collection(_collection)
        .where('tenantId', isEqualTo: tenantId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  // Get bookings for an owner
  Stream<List<BookingModel>> getOwnerBookings(String ownerId) {
    return _firestore
        .collection(_collection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  // Update booking status only
  Future<String?> updateBookingStatus(String bookingId, String status) async {
    try {
      await _firestore.collection(_collection).doc(bookingId).update({
        'status': status,
      });

      return null;
    } catch (e) {
      return 'Failed to update booking: $e';
    }
  }

  // Update booking and its property availability together
  Future<String?> updateBookingAndPropertyStatus(
    BookingModel booking,
    String status,
  ) async {
    try {
      final bookingRef = _firestore.collection(_collection).doc(booking.id);

      final propertyRef = _firestore
          .collection('properties')
          .doc(booking.propertyId);

      await _firestore.runTransaction((transaction) async {
        final bookingSnapshot = await transaction.get(bookingRef);

        if (!bookingSnapshot.exists) {
          throw Exception('Booking not found.');
        }

        // Confirmed = Booked; Rejected/Completed = Available
        if (booking.propertyId.isNotEmpty) {
          final propertySnapshot = await transaction.get(propertyRef);

          if (propertySnapshot.exists) {
            String availability;

            if (status == 'Confirmed') {
              availability = 'Booked';
            } else if (status == 'Rejected' || status == 'Completed') {
              availability = 'Available';
            } else {
              availability =
                  (propertySnapshot.data()?['availability'] ?? 'Available')
                      .toString();
            }

            transaction.update(propertyRef, {'availability': availability});
          }
        }

        transaction.update(bookingRef, {'status': status});
      });

      return null;
    } catch (e) {
      return 'Failed to update booking/property: $e';
    }
  }

  // Delete a booking
  Future<String?> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection(_collection).doc(bookingId).delete();
      return null;
    } catch (e) {
      return 'Failed to delete booking: $e';
    }
  }
}
