import 'dart:math' as math;

import 'package:ama_capstone_project_01/core/theme/app_theme.dart';
import 'package:ama_capstone_project_01/features/auth/cubit/auth_cubit.dart';
import 'package:ama_capstone_project_01/features/auth/models/app_user_model.dart';
import 'package:ama_capstone_project_01/features/chats/presentation/chat_list_screen.dart';
import 'package:ama_capstone_project_01/features/feed/presentation/feed_screen.dart';
import 'package:ama_capstone_project_01/features/notification/presentation/notifications_screen.dart';
import 'package:ama_capstone_project_01/features/registrar/presentation/registrar_screen.dart';
import 'package:ama_capstone_project_01/features/schedule/presentation/schedule_screen.dart';
import 'package:ama_capstone_project_01/features/search/presentation/campus_search_screen.dart';
import 'package:ama_capstone_project_01/features/settings/presentation/settings_screen.dart';
import 'package:ama_capstone_project_01/local_ai/cubit/local_ai_cubit.dart';
import 'package:ama_capstone_project_01/local_ai/cubit/local_ai_state.dart';
import 'package:ama_capstone_project_01/navigation/cubit/nav_cubit.dart';
import 'package:ama_capstone_project_01/navigation/cubit/role_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _unreadNotifications = 3;

  void _openGlobalAiSheet(BuildContext context, UserRole role) {
    context.read<LocalAiCubit>().syncRoleDefaults(role.name);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Color(0xFFE0E0E0),
      ),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _GlobalAiAssistantSheet(role: role),
    ).whenComplete(() {
      if (!mounted) return;
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarDividerColor: Color(0xFFE0E0E0),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final AppUserModel? currentUser = authState is Authenticated
            ? authState.user
            : null;

        return BlocBuilder<RoleCubit, UserRole>(
          builder: (context, role) {
            return BlocBuilder<NavCubit, int>(
              builder: (context, currentIndex) {
                const screens = [
                  FeedScreen(),
                  ScheduleScreen(),
                  ChatListScreen(),
                  RegistrarScreen(),
                ];

                final roleLabel = switch (role) {
                  UserRole.student => 'Student',
                  UserRole.faculty => 'Faculty',
                  UserRole.registrar => 'Registrar',
                };

                return Scaffold(
                  appBar: AppBar(
                    backgroundColor: AppColors.amaMaroon,
                    toolbarHeight: 64,
                    titleSpacing: 14,
                    title: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'AMAU Connect',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'General Trias - Cavite',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      // Current Logged-In User Menu, Settings & Log Out
                      PopupMenuButton<String>(
                        tooltip: 'Account, Settings & Log Out',
                        offset: const Offset(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onSelected: (value) {
                          if (value == 'settings') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                          } else if (value == 'logout') {
                            setState(() => _unreadNotifications = 3);
                            context.read<AuthCubit>().logout();
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem<String>(
                            enabled: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: AppColors.amaMaroon,
                                      child: Text(
                                        (currentUser?.fullName.isNotEmpty ??
                                                false)
                                            ? currentUser!.fullName[0]
                                                  .toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            currentUser?.fullName ??
                                                'AMAU User',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.5,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          Text(
                                            currentUser?.usnOrEmployeeId ??
                                                roleLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.amaMaroon,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.amaMaroonLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    currentUser?.sectionOrTitle ?? roleLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.amaMaroon,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          const PopupMenuItem<String>(
                            value: 'settings',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.settings_outlined,
                                  size: 18,
                                  color: Colors.black87,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Settings & Offline AI',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout, size: 18, color: Colors.red),
                                SizedBox(width: 10),
                                Text(
                                  'Log Out',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.account_circle,
                                color: Colors.white,
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  roleLabel,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: Colors.white,
                                size: 15,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Global Ask AMAU AI Assistant
                      IconButton(
                        tooltip: 'Ask AMAU AI',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        icon: const Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                        ),
                        onPressed: () => _openGlobalAiSheet(context, role),
                      ),

                      // Global Campus Search
                      IconButton(
                        tooltip: 'Search Campus',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CampusSearchScreen(),
                            ),
                          );
                        },
                      ),

                      // Role-Aware Notifications Bell
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: IconButton(
                          tooltip: 'Notifications',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 38,
                            minHeight: 38,
                          ),
                          icon: Badge(
                            isLabelVisible: _unreadNotifications > 0,
                            label: Text('$_unreadNotifications'),
                            child: const Icon(
                              Icons.notifications,
                              color: Colors.white,
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NotificationsScreen(
                                  onAllRead: () {
                                    setState(() => _unreadNotifications = 0);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  body: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: IndexedStack(
                        index: currentIndex,
                        children: screens,
                      ),
                    ),
                  ),
                  bottomNavigationBar: SafeArea(
                    top: false,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: Color(0xFFE0E0E0), width: 0.8),
                        ),
                      ),
                      child: Center(
                        heightFactor: 1.0,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: NavigationBar(
                            height: 68,
                            backgroundColor: Colors.white,
                            elevation: 0,
                            selectedIndex: currentIndex,
                            indicatorColor: AppColors.amaMaroonLight,
                            onDestinationSelected: (idx) =>
                                context.read<NavCubit>().setTab(idx),
                            destinations: [
                              const NavigationDestination(
                                icon: Icon(
                                  Icons.dynamic_feed_outlined,
                                  color: Colors.grey,
                                ),
                                selectedIcon: Icon(
                                  Icons.dynamic_feed,
                                  color: AppColors.amaMaroon,
                                ),
                                label: 'Feed',
                              ),
                              NavigationDestination(
                                icon: const Icon(
                                  Icons.calendar_today_outlined,
                                  color: Colors.grey,
                                ),
                                selectedIcon: const Icon(
                                  Icons.calendar_today,
                                  color: AppColors.amaMaroon,
                                ),
                                label: role == UserRole.faculty
                                    ? 'My Classes'
                                    : 'Schedule',
                              ),
                              const NavigationDestination(
                                icon: Icon(
                                  Icons.chat_bubble_outline,
                                  color: Colors.grey,
                                ),
                                selectedIcon: Icon(
                                  Icons.chat_bubble,
                                  color: AppColors.amaMaroon,
                                ),
                                label: 'Chats',
                              ),
                              const NavigationDestination(
                                icon: Icon(
                                  Icons.file_copy_outlined,
                                  color: Colors.grey,
                                ),
                                selectedIcon: Icon(
                                  Icons.file_copy,
                                  color: AppColors.amaMaroon,
                                ),
                                label: 'Registrar',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _GlobalAiAssistantSheet extends StatefulWidget {
  final UserRole role;

  const _GlobalAiAssistantSheet({required this.role});

  @override
  State<_GlobalAiAssistantSheet> createState() =>
      _GlobalAiAssistantSheetState();
}

class _GlobalAiAssistantSheetState extends State<_GlobalAiAssistantSheet> {
  final TextEditingController _promptCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _promptCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _submitPrompt(String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return;

    _promptCtrl.clear();
    await context.read<LocalAiCubit>().askWithLiveCubits(context, trimmed);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final keyboardInset = mediaQuery.viewInsets.bottom;
    final systemBottomPadding = mediaQuery.viewPadding.bottom;
    final effectiveBottomInset = math.max(keyboardInset, systemBottomPadding);

    return Padding(
      padding: EdgeInsets.only(bottom: effectiveBottomInset),
      child: SizedBox(
        height: mediaQuery.size.height * 0.78,
        child: BlocBuilder<LocalAiCubit, LocalAiState>(
          builder: (context, aiState) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.amaMaroonLight,
                        child: Icon(
                          Icons.auto_awesome,
                          color: AppColors.amaMaroon,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ask AMAU AI',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Firebase AI • recent AI turns + campus context',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (aiState.messages.isNotEmpty)
                        IconButton(
                          tooltip: 'Clear chat',
                          icon: const Icon(Icons.refresh, size: 20),
                          onPressed: () {
                            context.read<LocalAiCubit>().clearConversation(
                              roleName: widget.role.name,
                            );
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: aiState.messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.forum_outlined,
                                  size: 40,
                                  color: AppColors.amaMaroon,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Your AMAU Connect Campus Assistant',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Ask about campus updates or anything else. Your prompt, up to 6 previous AMAU AI turns, and limited campus context go to Firebase AI; private app chat messages and profile IDs are excluded.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.grey[600],
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.all(14),
                          itemCount:
                              aiState.messages.length +
                              (aiState.isThinking ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == aiState.messages.length) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Text(
                                    'AMAU AI is checking campus data...',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              );
                            }

                            final turn = aiState.messages[index];
                            return Align(
                              alignment: turn.isUser
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth: mediaQuery.size.width * 0.8,
                                ),
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: turn.isUser
                                      ? AppColors.amaMaroon
                                      : const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  turn.text,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.4,
                                    color: turn.isUser
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                if (aiState.quickSuggestions.isNotEmpty)
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: aiState.quickSuggestions.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final chipLabel = aiState.quickSuggestions[index];
                        return ActionChip(
                          label: Text(
                            chipLabel,
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: AppColors.amaMaroonLight,
                          side: BorderSide.none,
                          onPressed: () => _submitPrompt(chipLabel),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 6),
                const Divider(height: 1),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promptCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _submitPrompt,
                          decoration: InputDecoration(
                            hintText: 'Ask AMAU AI anything...',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _submitPrompt(_promptCtrl.text),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.amaMaroon,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.send, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
