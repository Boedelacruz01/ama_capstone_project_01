import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../models/app_user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final AppUserModel user;
  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  // Pre-configured verified accounts for 1-tap demo & department interviews
  static const AppUserModel demoStudent = AppUserModel(
    uid: 'uid_student_01',
    usnOrEmployeeId: '23001122334',
    fullName: 'Juan Dela Cruz',
    email: 'juan.delacruz@ama.edu.ph',
    role: UserRole.student,
    department: 'BSIT',
    sectionOrTitle: 'BSIT 3A • Verified Student',
  );

  static const AppUserModel demoFaculty = AppUserModel(
    uid: 'uid_faculty_01',
    usnOrEmployeeId: 'EMP-2021-089',
    fullName: 'Engr. Mark Santos',
    email: 'mark.santos@ama.edu.ph',
    role: UserRole.faculty,
    department: 'CCS',
    sectionOrTitle: 'CCS Faculty • Verified',
  );

  static const AppUserModel demoRegistrar = AppUserModel(
    uid: 'uid_registrar_01',
    usnOrEmployeeId: 'REG-2019-004',
    fullName: 'Office of the Registrar',
    email: 'registrar.cavite@ama.edu.ph',
    role: UserRole.registrar,
    department: 'Registrar',
    sectionOrTitle: 'Registrar Admin • AMA Cavite',
  );

  void loginWithDemoRole(UserRole role) {
    final user = switch (role) {
      UserRole.student => demoStudent,
      UserRole.faculty => demoFaculty,
      UserRole.registrar => demoRegistrar,
    };
    emit(Authenticated(user));
  }

  Future<void> loginWithCredentials({
    required String identifier, // 11-digit USN or AMA Email
    required String password,
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty || password.trim().isEmpty) {
      emit(const AuthError('Please enter your USN / Email and password.'));
      return;
    }

    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 500));

    // Match sample faculty/registrar or valid 11-digit student USN
    if (cleanId.toLowerCase().contains('santos') ||
        cleanId.toUpperCase().startsWith('EMP')) {
      emit(const Authenticated(demoFaculty));
    } else if (cleanId.toLowerCase().contains('registrar') ||
        cleanId.toUpperCase().startsWith('REG')) {
      emit(const Authenticated(demoRegistrar));
    } else if (RegExp(r'^\d{11}$').hasMatch(cleanId)) {
      emit(
        Authenticated(
          AppUserModel(
            uid: 'uid_$cleanId',
            usnOrEmployeeId: cleanId,
            fullName: 'Juan Dela Cruz',
            email: '$cleanId@ama.edu.ph',
            role: UserRole.student,
            department: 'BSIT',
            sectionOrTitle: 'BSIT 3A • Verified Student',
          ),
        ),
      );
    } else {
      emit(
        const AuthError(
          'Invalid ID. Enter an 11-digit Student USN (e.g. 23001122334) or Faculty ID.',
        ),
      );
    }
  }

  Future<void> registerUsnAccount({
    required String usnOrId,
    required String fullName,
    required String email,
    required String department,
    required String yearOrSection,
    required UserRole role,
  }) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 600));

    final newUser = AppUserModel(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      usnOrEmployeeId: usnOrId.trim(),
      fullName: fullName.trim(),
      email: email.trim(),
      role: role,
      department: department,
      sectionOrTitle: role == UserRole.student
          ? '$yearOrSection • Verified Student'
          : '$department ${role == UserRole.faculty ? "Faculty" : "Registrar"} • Verified',
    );

    emit(Authenticated(newUser));
  }

  void logout() {
    emit(const AuthInitial());
  }
}