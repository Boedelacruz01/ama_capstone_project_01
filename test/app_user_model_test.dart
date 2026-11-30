import 'package:flutter_test/flutter_test.dart';
import 'package:ama_capstone_project_01/features/auth/models/app_user_model.dart';
import 'package:ama_capstone_project_01/navigation/cubit/role_cubit.dart';

void main() {
  test('parses a student profile using the persisted role value', () {
    final user = AppUserModel.fromMap({
      'uid': 'student-uid',
      'usnOrEmployeeId': '23001122334',
      'fullName': 'Test Student',
      'email': 'student@example.com',
      'role': 'student',
      'department': 'BSIT',
      'sectionOrTitle': 'BSIT 3A • Student',
      'isVerified': true,
    });

    expect(user.role, UserRole.student);
    expect(user.usnOrEmployeeId, '23001122334');
  });

  test('rejects unsupported persisted roles', () {
    expect(
      () => AppUserModel.fromMap({
        'uid': 'user-uid',
        'usnOrEmployeeId': 'FAC-001',
        'fullName': 'Test Faculty',
        'email': 'faculty@example.com',
        'role': 'faculty_member',
        'department': 'CCS',
        'sectionOrTitle': 'CCS Faculty',
      }),
      throwsFormatException,
    );
  });
}
