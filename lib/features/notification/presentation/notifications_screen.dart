import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/auth/cubit/auth_cubit.dart';
import '../../../navigation/cubit/nav_cubit.dart';

class CampusNotificationItem {
  const CampusNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.icon,
    required this.iconColor,
    required this.targetTabIndex,
    required this.isRead,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final IconData icon;
  final Color iconColor;
  final int targetTabIndex;
  final bool isRead;

  factory CampusNotificationItem.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final timestamp = data['createdAt'];
    final date = timestamp is Timestamp ? timestamp.toDate() : null;
    final age = date == null ? null : DateTime.now().difference(date);
    final icon = switch (data['targetTabIndex']) {
      2 => Icons.chat_bubble,
      3 => Icons.description,
      _ => Icons.campaign,
    };
    final color = data['targetTabIndex'] == 2
        ? AppColors.virtualBlue
        : data['targetTabIndex'] == 3
        ? AppColors.successGreen
        : AppColors.amaMaroon;
    return CampusNotificationItem(
      id: document.id,
      title: data['title'] as String? ?? 'Campus update',
      body: data['body'] as String? ?? '',
      timeAgo: age == null
          ? 'Just now'
          : age.inMinutes < 60
          ? '${age.inMinutes}m ago'
          : age.inHours < 24
          ? '${age.inHours}h ago'
          : '${age.inDays}d ago',
      icon: icon,
      iconColor: color,
      targetTabIndex: data['targetTabIndex'] as int? ?? 0,
      isRead: data['isRead'] as bool? ?? false,
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  final VoidCallback? onAllRead;

  const NotificationsScreen({super.key, this.onAllRead});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    if (authState is! Authenticated) {
      return const Scaffold(
        body: Center(child: Text('Sign in to view notifications.')),
      );
    }

    final notificationCollection = FirebaseFirestore.instance
        .collection('notifications')
        .doc(authState.user.uid)
        .collection('items');
    final notificationsStream = notificationCollection
        .orderBy('createdAt', descending: true)
        .snapshots();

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
            onPressed: () async {
              try {
                final snapshot = await notificationCollection
                    .where('isRead', isEqualTo: false)
                    .get();
                final batch = FirebaseFirestore.instance.batch();
                for (final notification in snapshot.docs) {
                  batch.update(notification.reference, {'isRead': true});
                }
                await batch.commit();
                onAllRead?.call();
              } on FirebaseException catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      error.message ?? 'Could not mark notifications as read.',
                    ),
                  ),
                );
              }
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
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: notificationsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Could not load notifications: ${snapshot.error}',
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data!.docs
                  .map(CampusNotificationItem.fromDocument)
                  .toList(growable: false);
              if (items.isEmpty) {
                return const Center(child: Text('You have no notifications.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final reference = notificationCollection.doc(item.id);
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
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.35,
                              ),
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
                      onTap: () async {
                        try {
                          if (!item.isRead) {
                            await reference.update({'isRead': true});
                          }
                        } on FirebaseException catch (error) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                error.message ??
                                    'Could not update notification.',
                              ),
                            ),
                          );
                          return;
                        }
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        context.read<NavCubit>().setTab(item.targetTabIndex);
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
