import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../navigation/cubit/role_cubit.dart';
import 'admin_population_view.dart';
import 'student_registrar_view.dart';

class RegistrarScreen extends StatelessWidget {
  const RegistrarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoleCubit, UserRole>(
      builder: (context, role) {
        if (role == UserRole.registrar) {
          return const AdminPopulationView(isFacultyReadOnly: false);
        }
        if (role == UserRole.faculty) {
          return const AdminPopulationView(isFacultyReadOnly: true);
        }
        return const StudentRegistrarView();
      },
    );
  }
}