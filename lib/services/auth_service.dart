import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Register a new user
  Future<String?> registerUser({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
    required String role,
  }) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      UserModel user = UserModel(
        uid: credential.user!.uid,
        fullName: fullName.trim(),
        email: email.trim(),
        mobile: mobile.trim(),
        role: role.toLowerCase(),
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(user.toMap());

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Registration failed';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // Login an existing user
  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Login failed';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // Get currently logged-in user
  User? get currentUser => _auth.currentUser;

  // Update user profile in Firebase Authentication and Firestore
  Future<String?> updateUserProfile({
    required String fullName,
    required String email,
    required String mobile,
  }) async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        return 'Please login first.';
      }

      final updatedName = fullName.trim();
      final updatedEmail = email.trim();
      final updatedMobile = mobile.trim();

      // Update email in Firebase Authentication if changed
      if (user.email != updatedEmail) {
        await user.verifyBeforeUpdateEmail(updatedEmail);
      }

      // Update display name
      await user.updateDisplayName(updatedName);

      // Update user details in Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'fullName': updatedName,
        'email': updatedEmail,
        'mobile': updatedMobile,
      });

      await user.reload();

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Failed to update profile.';
    } catch (e) {
      return 'Something went wrong: $e';
    }
  }

  // Get user details from Firestore
  Future<UserModel?> getUserDetails(String uid) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> document = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!document.exists || document.data() == null) {
        return null;
      }

      return UserModel.fromMap(document.data()!, document.id);
    } catch (e) {
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}
