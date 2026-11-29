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