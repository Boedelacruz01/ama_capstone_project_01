import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/auth_repository.dart';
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

class AuthRegistrationPending extends AuthState {
  final String email;

  const AuthRegistrationPending(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthLoading());

  final AuthRepository _repository;

  Future<void> restoreSession() async {
    final user = _repository.currentUser;
    if (user == null) {
      emit(const AuthInitial());
      return;
    }
    try {
      emit(Authenticated(await _repository.fetchProfile(user.uid)));
    } on FirebaseException catch (error) {
      emit(AuthError(error.message ?? 'Could not load your account.'));
    } on StateError catch (error) {
      emit(AuthError(error.message));
    } on FormatException catch (error) {
      emit(AuthError(error.message));
    }
  }

  Future<void> loginWithCredentials({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.trim().isEmpty) {
      emit(const AuthError('Please enter your email and password.'));
      return;
    }

    emit(const AuthLoading());
    try {
      emit(
        Authenticated(
          await _repository.signInWithEmail(
            email: cleanEmail,
            password: password,
          ),
        ),
      );
    } on FirebaseAuthException catch (error) {
      emit(AuthError(error.message ?? 'Sign-in failed.'));
    } on FirebaseException catch (error) {
      emit(AuthError(error.message ?? 'Sign-in failed.'));
    } on StateError catch (error) {
      emit(AuthError(error.message));
    } on FormatException catch (error) {
      emit(AuthError(error.message));
    }
  }

  Future<void> registerStudent({
    required String usn,
    required String fullName,
    required String email,
    required String password,
    required String department,
    required String section,
  }) async {
    emit(const AuthLoading());
    try {
      final emailAddress = await _repository.registerStudent(
        usn: usn,
        fullName: fullName,
        email: email,
        password: password,
        department: department,
        section: section,
      );
      emit(AuthRegistrationPending(emailAddress));
    } on FirebaseAuthException catch (error) {
      emit(AuthError(error.message ?? 'Registration failed.'));
    } on FirebaseException catch (error) {
      emit(AuthError(error.message ?? 'Registration failed.'));
    } on StateError catch (error) {
      emit(AuthError(error.message));
    } on FormatException catch (error) {
      emit(AuthError(error.message));
    }
  }

  Future<void> logout() async {
    await _repository.signOut();
    emit(const AuthInitial());
  }
}
