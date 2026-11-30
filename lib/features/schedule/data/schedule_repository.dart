import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';

import '../../../navigation/cubit/role_cubit.dart';
import '../models/class_course_model.dart';

class ScheduleRepository {
  ScheduleRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<ClassCourseModel>> watchCourses({
    required UserRole role,
    required String uid,
    required String usn,
    required String section,
  }) {
    Query<Map<String, dynamic>> query = _firestore.collection('courses');
    if (role == UserRole.faculty) {
      query = query.where('professorUid', isEqualTo: uid);
    }

    return query.snapshots().switchMap((snapshot) {
      final documents = snapshot.docs
          .where((doc) {
            return role != UserRole.student ||
                (doc.data()['section'] as String?) == section;
          })
          .toList(growable: false);
      if (documents.isEmpty) return Stream.value(const <ClassCourseModel>[]);

      final rosterStreams = documents
          .map((document) {
            final enrollments = document.reference.collection('enrollments');
            if (role == UserRole.student) {
              return enrollments.doc(usn).snapshots().map((enrollment) {
                final data = enrollment.data();
                return enrollment.exists && data != null
                    ? <String>[data['usn'] as String]
                    : const <String>[];
              });
            }
            return enrollments.snapshots().map(
              (enrollmentSnapshot) => enrollmentSnapshot.docs
                  .map((enrollment) => enrollment.data()['usn'] as String)
                  .toList(growable: false),
            );
          })
          .toList(growable: false);

      return CombineLatestStream.list<List<String>>(rosterStreams).map(
        (rosters) => List<ClassCourseModel>.generate(
          documents.length,
          (index) => _courseFromDocument(
            documents[index],
            enrolledUsns: rosters[index],
          ),
        )..sort((a, b) => a.timeSlot.compareTo(b.timeSlot)),
      );
    });
  }

  Future<void> addCourse(ClassCourseModel course) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before adding a course.');
    await _firestore.collection('courses').doc(course.id).set({
      'subjectCode': course.subjectCode.trim(),
      'subjectTitle': course.subjectTitle.trim(),
      'section': course.section.trim(),
      'dayOfWeek': course.dayOfWeek,
      'timeSlot': course.timeSlot,
      'isOnCampus': course.isOnCampus,
      'roomOrLink': course.roomOrLink.trim(),
      'professorUid': user.uid,
      'professorName': course.professorName,
      'professorDept': course.professorDept,
      'consultationHours': course.consultationHours,
      'joinCode': course.joinCode,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> enrollStudentByUsn(String courseId, String rawUsn) async {
    final usn = rawUsn.trim();
    if (!RegExp(r'^\d{11}$').hasMatch(usn)) {
      throw StateError('Enter a valid 11-digit USN.');
    }
    final directory = await _firestore
        .collection('studentDirectory')
        .doc(usn)
        .get();
    if (!directory.exists || directory.data()?['active'] != true) {
      throw StateError('This USN is not active in the student directory.');
    }
    await _firestore
        .collection('courses')
        .doc(courseId)
        .collection('enrollments')
        .doc(usn)
        .set({'usn': usn, 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> removeStudentFromClass(String courseId, String rawUsn) {
    return _firestore
        .collection('courses')
        .doc(courseId)
        .collection('enrollments')
        .doc(rawUsn.trim())
        .delete();
  }

  ClassCourseModel _courseFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document, {
    required List<String> enrolledUsns,
  }) {
    final data = document.data();
    return ClassCourseModel(
      id: document.id,
      subjectCode: data['subjectCode'] as String? ?? '',
      subjectTitle: data['subjectTitle'] as String? ?? '',
      section: data['section'] as String? ?? '',
      dayOfWeek: data['dayOfWeek'] as String? ?? '',
      timeSlot: data['timeSlot'] as String? ?? '',
      isOnCampus: data['isOnCampus'] as bool? ?? false,
      roomOrLink: data['roomOrLink'] as String? ?? '',
      professorName: data['professorName'] as String? ?? '',
      professorDept: data['professorDept'] as String? ?? '',
      consultationHours: data['consultationHours'] as String? ?? '',
      joinCode: data['joinCode'] as String? ?? '',
      enrolledUsns: enrolledUsns,
    );
  }
}
