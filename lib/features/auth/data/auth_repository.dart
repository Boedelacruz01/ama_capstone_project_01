import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user_model.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  Future<AppUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase Authentication returned no signed-in user.');
    }
    if (!user.emailVerified) {
      try {
        await user.sendEmailVerification();
      } finally {
        await _auth.signOut();
      }
      throw StateError(
        'We sent a verification link to ${user.email ?? email.trim()}.',
      );
    }
    return fetchProfile(user.uid);
  }

  Future<String> registerStudent({
    required String usn,
    required String fullName,
    required String email,
    required String password,
    required String department,
    required String section,
  }) async {
    final cleanUsn = usn.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = fullName.trim();
    final cleanSection = section.trim();
    if (!RegExp(r'^\d{11}$').hasMatch(cleanUsn)) {
      throw StateError('Enter a valid 11-digit USN.');
    }
    if (cleanName.isEmpty || cleanSection.isEmpty) {
      throw StateError('Complete all profile fields.');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase Authentication returned no new user.');
    }

    try {
      final directory = await _readStudentDirectory(cleanUsn);
      final approved = directory.data();
      if (!directory.exists ||
          approved?['active'] != true ||
          (approved?['email'] as String?)?.trim().toLowerCase() != cleanEmail) {
        throw StateError(
          'This USN and email are not on the approved student directory.',
        );
      }

      await user.sendEmailVerification();
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'usnOrEmployeeId': cleanUsn,
        'fullName': cleanName,
        'email': cleanEmail,
        'role': 'student',
        'department': department,
        'sectionOrTitle': '$cleanSection • Student',
        'isVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException {
      await user.delete();
      rethrow;
    } on FirebaseException {
      await user.delete();
      rethrow;
    } on StateError {
      await user.delete();
      rethrow;
    }

    final emailAddress = user.email;
    if (emailAddress == null) {
      throw StateError('The new account has no email address.');
    }
    await _auth.signOut();
    return emailAddress;
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _readStudentDirectory(
    String usn,
  ) async {
    try {
      return await _firestore.collection('studentDirectory').doc(usn).get();
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw StateError(
          'This USN and email are not on the approved student directory.',
        );
      }
      rethrow;
    }
  }

  Future<AppUserModel> fetchProfile(String uid) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid) {
      throw StateError('Sign in before loading your account.');
    }
    await user.reload();
    final refreshedUser = _auth.currentUser;
    if (refreshedUser == null || !refreshedUser.emailVerified) {
      await _auth.signOut();
      throw StateError('Verify your email address before signing in.');
    }
    await refreshedUser.getIdToken(true);

    final profileRef = _firestore.collection('users').doc(uid);
    final snapshot = await profileRef.get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      await _auth.signOut();
      throw StateError(
        'No profile exists for this account. Ask an administrator to provision it.',
      );
    }

    final profileData = Map<String, dynamic>.from(data);
    if (profileData['role'] == 'student' && profileData['isVerified'] != true) {
      await profileRef.update({'isVerified': true});
      profileData['isVerified'] = true;
    }
    return AppUserModel.fromMap(profileData);
  }

  Future<void> signOut() => _auth.signOut();
}
