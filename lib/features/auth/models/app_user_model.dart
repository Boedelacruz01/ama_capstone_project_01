import 'package:equatable/equatable.dart';
import '../../../navigation/cubit/role_cubit.dart';

class AppUserModel extends Equatable {
  final String uid;
  final String usnOrEmployeeId; // 11-digit USN for students, Employee ID for staff
  final String fullName;
  final String email;
  final UserRole role;
  final String department; // e.g., BSIT, BSCS, BSCpE, BSA/BSBA, SHS
  final String sectionOrTitle; // e.g., 'BSIT 3A' or 'CCS Faculty'
  final bool isVerified;

  const AppUserModel({
    required this.uid,
    required this.usnOrEmployeeId,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.sectionOrTitle,
    this.isVerified = true,
  });

  factory AppUserModel.fromMap(Map<String, dynamic> data) {
    final roleName = data['role'];
    final role = UserRole.values.where((value) => value.name == roleName);
    if (role.isEmpty) {
      throw FormatException('Unknown user role: $roleName');
    }

    return AppUserModel(
      uid: data['uid'] as String,
      usnOrEmployeeId: data['usnOrEmployeeId'] as String,
      fullName: data['fullName'] as String,
      email: data['email'] as String,
      role: role.first,
      department: data['department'] as String,
      sectionOrTitle: data['sectionOrTitle'] as String,
      isVerified: data['isVerified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'usnOrEmployeeId': usnOrEmployeeId,
        'fullName': fullName,
        'email': email,
        'role': role.name,
        'department': department,
        'sectionOrTitle': sectionOrTitle,
        'isVerified': isVerified,
      };

  @override
  List<Object?> get props => [
        uid,
        usnOrEmployeeId,
        fullName,
        email,
        role,
        department,
        sectionOrTitle,
        isVerified,
      ];
}