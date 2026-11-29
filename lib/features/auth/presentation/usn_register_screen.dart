import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../cubit/auth_cubit.dart';

class UsnRegisterScreen extends StatefulWidget {
  const UsnRegisterScreen({super.key});

  @override
  State<UsnRegisterScreen> createState() => _UsnRegisterScreenState();
}

class _UsnRegisterScreenState extends State<UsnRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usnCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _sectionCtrl = TextEditingController(text: 'BSIT 3A');

  UserRole _selectedRole = UserRole.student;
  String _selectedDepartment = 'BSIT';

  final List<String> _departments = [
    'BSIT',
    'BSCS',
    'BSCpE',
    'BSA / BSBA',
    'SHS (ICT / STEM / ABM)',
    'Registrar Office',
  ];

  @override
  void dispose() {
    _usnCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _sectionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = _selectedRole == UserRole.student;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.amaMaroon,
        foregroundColor: Colors.white,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'USN & Role Verification',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Select Campus Role',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<UserRole>(
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        selectedBackgroundColor: AppColors.amaMaroon,
                        selectedForegroundColor: Colors.white,
                        foregroundColor: AppColors.amaMaroon,
                      ),
                      segments: const [
                        ButtonSegment(
                          value: UserRole.student,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Student',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        ButtonSegment(
                          value: UserRole.faculty,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Faculty',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        ButtonSegment(
                          value: UserRole.registrar,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Registrar',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                      selected: {_selectedRole},
                      onSelectionChanged: (set) {
                        setState(() => _selectedRole = set.first);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _usnCtrl,
                      keyboardType:
                          isStudent ? TextInputType.number : TextInputType.text,
                      maxLength: isStudent ? 11 : 15,
                      decoration: InputDecoration(
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            isStudent
                                ? '11-Digit University Student Number (USN)'
                                : 'AMA Employee / Faculty ID',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                        hintText: isStudent ? '23001122334' : 'EMP-2026-001',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (val) {
                        final text = val?.trim() ?? '';
                        if (isStudent && !RegExp(r'^\d{11}$').hasMatch(text)) {
                          return 'Enter a valid 11-digit AMA USN';
                        }
                        if (!isStudent && text.isEmpty) {
                          return 'Employee ID is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'Juan Dela Cruz',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Full name is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: InputDecoration(
                        labelText: 'AMA Email Address',
                        hintText: 'name@ama.edu.ph',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (val) => (val == null || !val.contains('@'))
                          ? 'Enter a valid email address'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedDepartment,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Program / Department',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _departments
                          .map(
                            (dept) => DropdownMenuItem(
                              value: dept,
                              child: Text(
                                dept,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedDepartment = val);
                        }
                      },
                    ),
                    if (isStudent) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _sectionCtrl,
                        decoration: InputDecoration(
                          labelText: 'Year & Section',
                          hintText: 'e.g. BSIT 3A',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            context.read<AuthCubit>().registerUsnAccount(
                                  usnOrId: _usnCtrl.text,
                                  fullName: _nameCtrl.text,
                                  email: _emailCtrl.text,
                                  department: _selectedDepartment,
                                  yearOrSection: _sectionCtrl.text,
                                  role: _selectedRole,
                                );
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.amaMaroon,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Complete USN Verification',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}