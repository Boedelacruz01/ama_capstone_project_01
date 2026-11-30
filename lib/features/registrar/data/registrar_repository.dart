import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../auth/models/app_user_model.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../models/registrar_models.dart';

class RegistrarRepository {
  RegistrarRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<DocumentRequestModel>> watchRequests(AppUserModel user) {
    if (user.role == UserRole.faculty) {
      return Stream.value(const []);
    }
    Query<Map<String, dynamic>> query = _firestore.collection(
      'registrarRequests',
    );
    if (user.role == UserRole.student) {
      query = query.where('studentUid', isEqualTo: user.uid);
    }
    return query.snapshots().map((snapshot) {
      final requests = snapshot.docs
          .map(_requestFromDocument)
          .toList(growable: true);
      requests.sort((a, b) => b.id.compareTo(a.id));
      return requests;
    });
  }

  Stream<List<CoursePopulationModel>> watchPopulations() {
    return _firestore
        .collection('coursePopulations')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) {
                final data = doc.data();
                return CoursePopulationModel(
                  programCode: data['programCode'] as String? ?? doc.id,
                  programName: data['programName'] as String,
                  firstYear: data['firstYear'] as int,
                  secondYear: data['secondYear'] as int,
                  thirdYear: data['thirdYear'] as int,
                  fourthYear: data['fourthYear'] as int,
                );
              })
              .toList(growable: false),
        );
  }

  Future<void> savePopulation(CoursePopulationModel population) async {
    if (population.programCode.trim().isEmpty ||
        population.programName.trim().isEmpty ||
        [
          population.firstYear,
          population.secondYear,
          population.thirdYear,
          population.fourthYear,
        ].any((studentCount) => studentCount < 0)) {
      throw StateError('Enter a program and non-negative student counts.');
    }
    await _firestore
        .collection('coursePopulations')
        .doc(population.programCode)
        .set({
          'programCode': population.programCode,
          'programName': population.programName.trim(),
          'firstYear': population.firstYear,
          'secondYear': population.secondYear,
          'thirdYear': population.thirdYear,
          'fourthYear': population.fourthYear,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> deletePopulation(String programCode) async {
    await _firestore.collection('coursePopulations').doc(programCode).delete();
  }

  Future<void> saveClearance(ClearanceItemModel item) async {
    final usn = item.studentUsn.trim();
    final officeName = item.officeName.trim();
    if (!RegExp(r'^\d{11}$').hasMatch(usn) || officeName.isEmpty) {
      throw StateError('Enter a valid 11-digit USN and office name.');
    }
    final studentUid = await _studentUidForUsn(usn);
    final reference = item.id.isEmpty
        ? _firestore.collection('clearanceItems').doc()
        : _firestore.collection('clearanceItems').doc(item.id);
    await reference.set({
      'studentUid': studentUid,
      'studentUsn': usn,
      'officeName': officeName,
      'remarks': item.remarks.trim(),
      'isCleared': item.isCleared,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteClearance(String id) async {
    await _firestore.collection('clearanceItems').doc(id).delete();
  }

  Future<String> _studentUidForUsn(String usn) async {
    final snapshot = await _firestore
        .collection('users')
        .where('usnOrEmployeeId', isEqualTo: usn)
        .get();
    final students = snapshot.docs.where((document) {
      final data = document.data();
      return data['role'] == 'student' && data['isVerified'] == true;
    }).toList();
    if (students.isEmpty) {
      throw StateError('No verified student account was found for USN $usn.');
    }
    if (students.length > 1) {
      throw StateError('More than one verified account uses USN $usn.');
    }
    return students.single.id;
  }

  Stream<List<ClearanceItemModel>> watchClearance(AppUserModel user) {
    if (user.role == UserRole.faculty) {
      return Stream.value(const []);
    }
    Query<Map<String, dynamic>> query = _firestore.collection('clearanceItems');
    if (user.role == UserRole.student) {
      query = query.where('studentUid', isEqualTo: user.uid);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) {
            final data = doc.data();
            return ClearanceItemModel(
              id: doc.id,
              studentUid: data['studentUid'] as String,
              studentUsn: data['studentUsn'] as String,
              officeName: data['officeName'] as String,
              remarks: data['remarks'] as String,
              isCleared: data['isCleared'] as bool,
            );
          })
          .toList(growable: false),
    );
  }

  Future<void> submitRequest({
    required AppUserModel user,
    required String documentType,
    required String purpose,
  }) async {
    if (user.role != UserRole.student) {
      throw StateError('Only student accounts can submit registrar requests.');
    }
    final trimmedPurpose = purpose.trim();
    await _firestore.collection('registrarRequests').add({
      'studentUid': user.uid,
      'studentName': user.fullName,
      'studentUsn': user.usnOrEmployeeId,
      'program': user.sectionOrTitle,
      'documentType': documentType,
      'purpose': trimmedPurpose.isEmpty
          ? 'General Academic Purpose'
          : trimmedPurpose,
      'referenceCode': 'AMA-REG-${DateTime.now().millisecondsSinceEpoch}',
      'status': 'submitted',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> advanceRequestStatus(String requestId) async {
    final reference = _firestore.collection('registrarRequests').doc(requestId);
    final staffUid = _auth.currentUser?.uid;
    if (staffUid == null) {
      throw StateError('Sign in before updating a registrar request.');
    }
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw StateError('This registrar request no longer exists.');
      }
      final current = data['status'] as String?;
      final next = switch (current) {
        'submitted' => 'processing',
        'processing' => 'readyForPickup',
        'readyForPickup' => 'claimed',
        'claimed' => 'claimed',
        _ => throw StateError('This request has an unsupported status.'),
      };
      transaction.update(reference, {
        'status': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(
        _firestore
            .collection('notifications')
            .doc(data['studentUid'] as String)
            .collection('items')
            .doc(),
        {
          'title': 'Registrar request updated',
          'body': '${data['referenceCode']} is now $next.',
          'targetTabIndex': 3,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
          'createdBy': staffUid,
        },
      );
    });
  }

  DocumentRequestModel _requestFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final status = switch (data['status']) {
      'submitted' => RequestStatus.submitted,
      'processing' => RequestStatus.processing,
      'readyForPickup' => RequestStatus.readyForPickup,
      'claimed' => RequestStatus.claimed,
      final value => throw FormatException(
        'Unknown registrar request status: $value',
      ),
    };
    final createdAt = data['createdAt'];
    final requestedDate = createdAt is Timestamp
        ? '${createdAt.toDate().month}/${createdAt.toDate().day}/${createdAt.toDate().year}'
        : 'Pending';
    return DocumentRequestModel(
      id: doc.id,
      studentUid: data['studentUid'] as String,
      referenceCode: data['referenceCode'] as String,
      studentName: data['studentName'] as String,
      studentUsn: data['studentUsn'] as String,
      program: data['program'] as String,
      documentType: data['documentType'] as String,
      purpose: data['purpose'] as String,
      dateRequested: requestedDate,
      status: status,
    );
  }
}
