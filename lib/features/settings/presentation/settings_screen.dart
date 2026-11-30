import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/models/app_user_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification Preferences
  bool _notifyMandatoryAdvisories = true;
  bool _notifyScheduleShifts = true;
  bool _notifyRegistrarUpdates = true;

  // Admin / Registrar Controls
  String _activeTrimester = 'Trimester 2 • SY 2026–2027';
  bool _strictUsnVerification = true;
  String? _settingsUid;

  Future<void> _loadSettings(String uid) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('userSettings')
          .doc(uid)
          .get();
      final preferences = snapshot.data()?['notificationPreferences'];
      if (mounted && preferences is Map<String, dynamic>) {
        setState(() {
          _notifyMandatoryAdvisories =
              preferences['mandatoryAdvisories'] as bool? ?? true;
          _notifyScheduleShifts =
              preferences['scheduleShifts'] as bool? ?? true;
          _notifyRegistrarUpdates =
              preferences['registrarUpdates'] as bool? ?? true;
        });
      }
      final campusSnapshot = await FirebaseFirestore.instance
          .collection('campusSettings')
          .doc('current')
          .get();
      final campusSettings = campusSnapshot.data();
      if (mounted && campusSettings != null) {
        setState(() {
          _activeTrimester =
              campusSettings['activeTrimester'] as String? ?? _activeTrimester;
          _strictUsnVerification =
              campusSettings['strictUsnVerification'] as bool? ??
              _strictUsnVerification;
        });
      }
    } on FirebaseException catch (error) {
      _showSettingsError(error.message ?? 'Could not load your settings.');
    }
  }

  Future<void> _saveNotificationPreferences() async {
    final uid = _settingsUid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('userSettings').doc(uid).set({
        'notificationPreferences': {
          'mandatoryAdvisories': _notifyMandatoryAdvisories,
          'scheduleShifts': _notifyScheduleShifts,
          'registrarUpdates': _notifyRegistrarUpdates,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      _showSettingsError(error.message ?? 'Could not save your settings.');
    }
  }

  Future<void> _saveCampusSetting(String field, Object value) async {
    try {
      await FirebaseFirestore.instance
          .collection('campusSettings')
          .doc('current')
          .set({
            field: value,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      _showSettingsError(error.message ?? 'Could not save campus settings.');
    }
  }

  void _showSettingsError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade800),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final AppUserModel? user = authState is Authenticated
            ? authState.user
            : null;
        if (user != null && _settingsUid != user.uid) {
          _settingsUid = user.uid;
          _loadSettings(user.uid);
        }
        final isRegistrar = user?.role == UserRole.registrar;
        final isFaculty = user?.role == UserRole.faculty;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.amaMaroon,
            foregroundColor: Colors.white,
            title: const Text(
              'Settings & Offline AI',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // 1. Verified Campus Identity Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.amaMaroon,
                          child: Text(
                            (user?.fullName.isNotEmpty ?? false)
                                ? user!.fullName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      user?.fullName ?? 'AMAU User',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified,
                                    size: 18,
                                    color: AppColors.amaMaroon,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ID / USN: ${user?.usnOrEmployeeId ?? 'N/A'} • ${user?.department ?? 'AMA Cavite'}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.email ?? '',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 2. Firebase AI Assistant
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              color: Color(0xFF6A1B9A),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Firebase AI Assistant',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Generated answers require an internet connection. '
                          'Your prompt, up to 6 previous AMAU AI turns, and '
                          'limited campus context are sent to Firebase AI. '
                          'Private app chat messages and profile identifiers '
                          'are excluded.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 3. Push Notification Preferences (All Roles)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Campus Alerts & Notifications',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.amaMaroon,
                          title: const Text(
                            'Mandatory Faculty & Dean Advisories',
                            style: TextStyle(fontSize: 13.5),
                          ),
                          value: _notifyMandatoryAdvisories,
                          onChanged: (val) {
                            setState(() => _notifyMandatoryAdvisories = val);
                            _saveNotificationPreferences();
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.amaMaroon,
                          title: const Text(
                            'Hybrid Class Mode & Room Changes',
                            style: TextStyle(fontSize: 13.5),
                          ),
                          value: _notifyScheduleShifts,
                          onChanged: (val) {
                            setState(() => _notifyScheduleShifts = val);
                            _saveNotificationPreferences();
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.amaMaroon,
                          title: const Text(
                            'Registrar Document Pickup Alerts',
                            style: TextStyle(fontSize: 13.5),
                          ),
                          value: _notifyRegistrarUpdates,
                          onChanged: (val) {
                            setState(() => _notifyRegistrarUpdates = val);
                            _saveNotificationPreferences();
                          },
                        ),
                      ],
                    ),
                  ),

                  // 4. Registrar / Faculty Administrative Controls
                  if (isRegistrar || isFaculty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.amaMaroon.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.admin_panel_settings,
                                color: AppColors.amaMaroon,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isRegistrar
                                    ? 'Registrar Administration Controls'
                                    : 'Faculty Roster Controls',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.amaMaroon,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (isRegistrar) ...[
                            DropdownButtonFormField<String>(
                              initialValue: _activeTrimester,
                              decoration: InputDecoration(
                                labelText: 'Active Campus Trimester',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Trimester 1 • SY 2026–2027',
                                  child: Text('Trimester 1 • SY 2026–2027'),
                                ),
                                DropdownMenuItem(
                                  value: 'Trimester 2 • SY 2026–2027',
                                  child: Text('Trimester 2 • SY 2026–2027'),
                                ),
                                DropdownMenuItem(
                                  value: 'Trimester 3 • SY 2026–2027',
                                  child: Text('Trimester 3 • SY 2026–2027'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _activeTrimester = val);
                                  _saveCampusSetting('activeTrimester', val);
                                }
                              },
                            ),
                            const SizedBox(height: 6),
                          ],
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: AppColors.amaMaroon,
                            title: const Text(
                              'Enforce 11-Digit USN Validation',
                              style: TextStyle(fontSize: 13.5),
                            ),
                            subtitle: const Text(
                              'Only verified AMA Cavite USNs can join class channels',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            value: _strictUsnVerification,
                            onChanged: isRegistrar
                                ? (val) {
                                    setState(
                                      () => _strictUsnVerification = val,
                                    );
                                    _saveCampusSetting(
                                      'strictUsnVerification',
                                      val,
                                    );
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // 5. Log Out Button
                  SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        context.read<AuthCubit>().logout();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red[700],
                        side: BorderSide(color: Colors.red[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text(
                        'Log Out of AMAU Connect',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
