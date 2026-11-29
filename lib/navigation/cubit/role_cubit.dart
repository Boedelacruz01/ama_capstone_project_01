// lib/navigation/cubit/role_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

enum UserRole { student, faculty, registrar }

class RoleCubit extends Cubit<UserRole> {
  RoleCubit() : super(UserRole.student);

  void switchRole(UserRole newRole) => emit(newRole);
}