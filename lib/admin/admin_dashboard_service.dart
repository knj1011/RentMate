import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboardData {
  final int totalUsers;
  final int totalProperties;
  final int totalBookings;
  final int pendingBookings;

  final List<Map<String, dynamic>> recentActivities;

  AdminDashboardData({
    required this.totalUsers,
    required this.totalProperties,
    required this.totalBookings,
    required this.pendingBookings,
    required this.recentActivities,
  });
}

class AdminDashboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Verify Admin

  Future<bool> verifyAdmin() async {
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      return false;
    }

    final adminDocument = await _firestore
        .collection('users')
        .doc(currentUser.uid)
        .get();

    if (!adminDocument.exists) {
      return false;
    }

    final data = adminDocument.data();

    return data != null && data['role'] == 'admin';
  }

  // Real-time Dashboard Data

  Stream<AdminDashboardData> watchDashboard() {
    final controller = StreamController<AdminDashboardData>();

    QuerySnapshot<Map<String, dynamic>>? usersSnapshot;
    QuerySnapshot<Map<String, dynamic>>? propertiesSnapshot;
    QuerySnapshot<Map<String, dynamic>>? bookingsSnapshot;
    QuerySnapshot<Map<String, dynamic>>? pendingSnapshot;
    QuerySnapshot<Map<String, dynamic>>? activitiesSnapshot;

    StreamSubscription? usersSubscription;
    StreamSubscription? propertiesSubscription;
    StreamSubscription? bookingsSubscription;
    StreamSubscription? pendingSubscription;
    StreamSubscription? activitiesSubscription;

    void emitDashboard() {
      if (controller.isClosed) return;

      if (usersSnapshot == null ||
          propertiesSnapshot == null ||
          bookingsSnapshot == null ||
          pendingSnapshot == null ||
          activitiesSnapshot == null) {
        return;
      }

      final users = usersSnapshot!.docs.where((doc) {
        return doc.data()['role'] != 'admin';
      }).length;

      final activities = activitiesSnapshot!.docs.map((doc) {
        return {...doc.data(), 'id': doc.id};
      }).toList();

      controller.add(
        AdminDashboardData(
          totalUsers: users,
          totalProperties: propertiesSnapshot!.size,
          totalBookings: bookingsSnapshot!.size,
          pendingBookings: pendingSnapshot!.size,
          recentActivities: activities,
        ),
      );
    }

    void handleError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    }

    usersSubscription = _firestore.collection('users').snapshots().listen((
      snapshot,
    ) {
      usersSnapshot = snapshot;
      emitDashboard();
    }, onError: handleError);

    propertiesSubscription = _firestore
        .collection('properties')
        .snapshots()
        .listen((snapshot) {
          propertiesSnapshot = snapshot;
          emitDashboard();
        }, onError: handleError);

    bookingsSubscription = _firestore.collection('bookings').snapshots().listen(
      (snapshot) {
        bookingsSnapshot = snapshot;
        emitDashboard();
      },
      onError: handleError,
    );

    pendingSubscription = _firestore
        .collection('bookings')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .listen((snapshot) {
          pendingSnapshot = snapshot;
          emitDashboard();
        }, onError: handleError);

    activitiesSubscription = _firestore
        .collection('activities')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .snapshots()
        .listen((snapshot) {
          activitiesSnapshot = snapshot;
          emitDashboard();
        }, onError: handleError);

    controller.onCancel = () async {
      await Future.wait([
        if (usersSubscription != null) usersSubscription.cancel(),
        if (propertiesSubscription != null) propertiesSubscription.cancel(),
        if (bookingsSubscription != null) bookingsSubscription.cancel(),
        if (pendingSubscription != null) pendingSubscription.cancel(),
        if (activitiesSubscription != null) activitiesSubscription.cancel(),
      ]);
    };

    return controller.stream;
  }

  // Add Recent Activity

  Future<void> addActivity({
    required String title,
    required String subtitle,
    required String type,
  }) async {
    await _firestore.collection('activities').add({
      'title': title,
      'subtitle': subtitle,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
