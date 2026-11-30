import 'package:cloud_firestore/cloud_firestore.dart';

class StudentDirectoryEntry {
  const StudentDirectoryEntry({
    required this.usn,
    required this.email,
    required this.active,
  });

  final String usn;
  final String email;
  final bool active;

  factory StudentDirectoryEntry.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw FormatException('Student directory entry ${snapshot.id} is empty.');
    }
    return StudentDirectoryEntry(
      usn: snapshot.id,
      email: data['email'] as String,
      active: data['active'] as bool,
    );
  }
}

class StudentDirectoryRepository {
  StudentDirectoryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<StudentDirectoryEntry>> watchEntries() {
    return _firestore
        .collection('studentDirectory')
        .orderBy(FieldPath.documentId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(StudentDirectoryEntry.fromSnapshot)
              .toList(growable: false),
        );
  }

  Future<void> saveEntry({
    required String usn,
    required String email,
    required bool active,
    bool isNew = false,
  }) async {
    final cleanUsn = usn.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (!RegExp(r'^\d{11}$').hasMatch(cleanUsn)) {
      throw StateError('Enter a valid 11-digit USN.');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      throw StateError('Enter a valid email address.');
    }

    final reference = _firestore.collection('studentDirectory').doc(cleanUsn);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (isNew && snapshot.exists) {
        throw StateError('A directory entry already exists for this USN.');
      }
      if (!isNew && !snapshot.exists) {
        throw StateError('This student directory entry no longer exists.');
      }
      transaction.set(reference, {
        'email': cleanEmail,
        'active': active,
        if (isNew) 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> deleteEntry(String usn) {
    return _firestore.collection('studentDirectory').doc(usn).delete();
  }
}
