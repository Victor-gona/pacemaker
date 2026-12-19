
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        throw const AuthException('Login failed. Please try again.');
      }

      final doc = await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!doc.exists) {
        await _auth.signOut();
        throw const AuthException(
          'Your account profile was not found. Contact your administrator.',
        );
      }

      final data = doc.data()!;

      if (data['active'] == false) {
        await _auth.signOut();
        throw const AuthException(
          'Your account has been deactivated. Contact your administrator.',
        );
      }

      final role = switch (data['role']) {
        'volunteer' => UserRole.volunteer,
        'coordinator' => UserRole.coordinator,
        'superCoordinator' || 'super_coordinator' =>
        UserRole.superCoordinator,
        _ => null,
      };

      if (role == null) {
        await _auth.signOut();
        throw const AuthException('Your account has an invalid role.');
      }

      if (role != expectedRole) {
        await _auth.signOut();
        throw AuthException(
          'This account is not registered as a ${expectedRole.label}.',
        );
      }

      return AppUser(
        id: firebaseUser.uid,
        name: data['name'] ?? '',
        email: data['email'] ?? firebaseUser.email ?? '',
        role: role,
        mustChangePassword: data['mustChangePassword'] ?? false,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('FIREBASE AUTH ERROR: ${e.code}');
      debugPrint('FIREBASE AUTH MESSAGE: ${e.message}');

      throw AuthException(
        'Firebase error: ${e.code} - ${e.message ?? "Unknown error"}',
      );
    } on FirebaseException catch (e) {
      debugPrint('FIRESTORE ERROR: ${e.code}');
      debugPrint('FIRESTORE MESSAGE: ${e.message}');

      throw AuthException(
        'Database error: ${e.code} - ${e.message ?? "Unknown error"}',
      );
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<AppUser> changePassword({
    required String userId,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;

      if (user == null || user.uid != userId) {
        throw const AuthException('Please log in again.');
      }

      await user.updatePassword(newPassword);

      await _db.collection('users').doc(userId).update({
        'mustChangePassword': false,
      });

      final doc = await _db.collection('users').doc(userId).get();
      final data = doc.data()!;

      final role = switch (data['role']) {
        'volunteer' => UserRole.volunteer,
        'coordinator' => UserRole.coordinator,
        'superCoordinator' || 'super_coordinator' =>
        UserRole.superCoordinator,
        _ => null,
      };

      if (role == null) {
        throw const AuthException('Your account has an invalid role.');
      }

      return AppUser(
        id: user.uid,
        name: data['name'] ?? '',
        email: data['email'] ?? user.email ?? '',
        role: role,
        mustChangePassword: false,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        e.code == 'requires-recent-login'
            ? 'Please log out and log in again before changing your password.'
            : 'Could not update your password. Please try again.',
      );
    } on FirebaseException {
      throw const AuthException(
        'Could not update your account profile. Please try again.',
      );
    }
  }
}
