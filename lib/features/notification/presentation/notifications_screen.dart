import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/nav_cubit.dart';
import '../../../navigation/cubit/role_cubit.dart';

class CampusNotificationItem {
  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final IconData icon;
  final Color iconColor;
  final int targetTabIndex;
  bool isRead;

  CampusNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.icon,
    required this.iconColor,
    required this.targetTabIndex,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  final VoidCallback? onAllRead;
  const NotificationsScreen({super.key, this.onAllRead});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<CampusNotificationItem> _items;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final role = context.read<RoleCubit>().state;
    _items = _buildRoleNotifications(role);
  }

  List<CampusNotificationItem> _buildRoleNotifications(UserRole role) {
    if (role == UserRole.registrar) {
      return [
        CampusNotificationItem(
          id: 'n_reg_1',
          title: 'New TOR Evaluation Request',
          body:
              'Sarah Delos Reyes (USN 23009988776) submitted a Transcript of Records request.',
          timeAgo: '10m ago',
          icon: Icons.description,
          iconColor: AppColors.amaMaroon,
          targetTabIndex: 3,
        ),
        CampusNotificationItem(
          id: 'n_reg_2',
          title: 'Trimester 2 USN Verification Sync',
          body: '1,477 active student USNs verified across 5 campus programs.',
          timeAgo: '2h ago',
          icon: Icons.groups,
          iconColor: AppColors.successGreen,
          targetTabIndex: 3,
        ),
      ];
    }

    if (role == UserRole.faculty) {
      return [
        CampusNotificationItem(
          id: 'n_fac_1',
          title: '42 / 50 Students Acknowledged Advisory',
          body:
              'BSIT 3A & 3B students confirmed your Virtual Lab Mode notice.',
          timeAgo: '25m ago',
          icon: Icons.check_circle,
          iconColor: AppColors.successGreen,
          targetTabIndex: 0,
        ),
        CampusNotificationItem(
          id: 'n_fac_2',
          title: '14 Unread Messages in IT3201',
          body:
              'Students asked questions about Lab Activity 04 rubric in #General.',
          timeAgo: '1h ago',
          icon: Icons.chat_bubble,
          iconColor: AppColors.virtualBlue,
          targetTabIndex: 2,
        ),
      ];
    }

    // Student Notifications
    return [
      CampusNotificationItem(
        id: 'n_stu_1',
        title: 'Certificate of Enrollment Ready for Pickup',
        body:
            'Ref AMA-REG-0412 is ready. Tap to view your QR Claim Stub for Window 1.',
        timeAgo: '15m ago',
        icon: Icons.qr_code_2,
        iconColor: AppColors.successGreen,
        targetTabIndex: 3,
      ),
      CampusNotificationItem(
        id: 'n_stu_2',
        title: 'Mandatory Advisory • Engr. Mark Santos',
        body:
            'Tomorrow’s BSIT 3A lab session is moved to Virtual Mode. Tap to acknowledge.',
        timeAgo: '2h ago',
        icon: Icons.campaign,
        iconColor: AppColors.amaMaroon,
        targetTabIndex: 0,
      ),
      CampusNotificationItem(
        id: 'n_stu_3',
        title: '14 New Messages in IT3201 Class Group',
        body:
            'Virtual meeting link and Lab Activity 04 rubric posted. Use Local AI to catch up.',
        timeAgo: '3h ago',
        icon: Icons.groups,
        iconColor: AppColors.virtualBlue,
        targetTabIndex: 2,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.amaMaroon,
        foregroundColor: Colors.white,
        title: const Text(
          'Campus Notifications',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                for (final item in _items) {
                  item.isRead = true;
                }
              });
              widget.onAllRead?.call();
            },
            child: const Text(
              'Mark all read',
              style: TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: item.isRead
                      ? Colors.white
                      : AppColors.amaMaroonLight.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: item.iconColor.withValues(alpha: 0.14),
                    child: Icon(item.icon, color: item.iconColor, size: 22),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: item.isRead
                                ? FontWeight.w600
                                : FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.amaMaroon,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.body,
                          style: const TextStyle(fontSize: 12.5, height: 1.35),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.timeAgo,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  onTap: () {
                    setState(() => item.isRead = true);
                    Navigator.pop(context);
                    context.read<NavCubit>().setTab(item.targetTabIndex);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}