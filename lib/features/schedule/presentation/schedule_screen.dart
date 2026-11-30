import 'package:ama_capstone_project_01/features/schedule/cubit/schedule_cubit.dart';
import 'package:ama_capstone_project_01/features/schedule/cubit/schedule_state.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/nav_cubit.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../chats/cubit/chat_cubit.dart';
import '../../chats/models/chat_models.dart';
import '../../chats/presentation/chat_room_screen.dart';
import '../models/class_course_model.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScheduleCubit, ScheduleState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: Colors.red.shade800,
          ),
        );
      },
      child: BlocBuilder<RoleCubit, UserRole>(
        builder: (context, role) {
          if (role == UserRole.faculty) {
            return const _FacultyClassesView();
          }
          return const _StudentTimetableView();
        },
      ),
    );
  }
}

// ============================================================================
// 1. STUDENT VIEW: Hybrid Weekly Schedule & Assigned Professors
// ============================================================================
class _StudentTimetableView extends StatelessWidget {
  const _StudentTimetableView();

  static const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final subtitleText = authState is Authenticated
        ? 'USN: ${authState.user.usnOrEmployeeId} • ${authState.user.sectionOrTitle}'
        : 'USN: 23001122334 • BSIT 3A (Hybrid)';

    return BlocBuilder<ScheduleCubit, ScheduleState>(
      builder: (context, state) {
        final dayCourses = state.courses
            .where((c) => c.dayOfWeek == state.selectedDay)
            .toList();

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Student Header Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.amaMaroonLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.calendar_month,
                      color: AppColors.amaMaroon,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'My Class Schedule',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            subtitleText,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Day Selector Strip (Responsive Expanded Row)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: _days.map((day) {
                  final isSelected = state.selectedDay == day;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => context.read<ScheduleCubit>().selectDay(day),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.amaMaroon
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            day,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 12),

            // Class Cards for Selected Day
            if (dayCourses.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_available,
                      size: 42,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No scheduled classes for ${state.selectedDay}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...dayCourses.map((course) => _StudentCourseCard(course: course)),
          ],
        );
      },
    );
  }
}

class _StudentCourseCard extends StatelessWidget {
  final ClassCourseModel course;
  const _StudentCourseCard({required this.course});

  @override
  Widget build(BuildContext context) {
    final badgeColor = course.isOnCampus
        ? AppColors.amaMaroon
        : AppColors.virtualBlue;
    final badgeBg = course.isOnCampus
        ? AppColors.amaMaroonLight
        : const Color(0xFFE3F2FD);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: badgeColor, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${course.subjectCode} • ${course.section}',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: badgeColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    course.isOnCampus ? 'On-Campus' : 'Virtual',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            course.subjectTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, size: 15, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  course.timeSlot,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                course.isOnCampus
                    ? Icons.location_on_outlined
                    : Icons.videocam_outlined,
                size: 15,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  course.roomOrLink,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              const CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.amaMaroon,
                child: Icon(Icons.person, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        course.professorName,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Text(
                      'Consult: ${course.consultationHours}',
                      maxLines: 2,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () async {
                  final chatCubit = context.read<ChatCubit>();
                  final normalizedCode = course.subjectCode
                      .trim()
                      .toUpperCase();
                  final hadUnread = chatCubit.state.channels.any(
                    (ch) =>
                        ch.type == ChannelType.classGroup &&
                        ch.title.toUpperCase().contains(normalizedCode) &&
                        ch.unreadCount > 0,
                  );

                  try {
                    final channel = await chatCubit.openOrCreateClassChannel(
                      subjectCode: course.subjectCode,
                      subjectTitle: course.subjectTitle,
                      section: course.section,
                      instructorName: course.professorName,
                    );

                    if (!context.mounted) return;
                    context.read<NavCubit>().setTab(2);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatRoomScreen(
                          channelId: channel.id,
                          showAiPromptBanner: hadUnread,
                        ),
                      ),
                    );
                  } on FirebaseException catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error.message ??
                                'Only verified staff can create class channels. '
                                    'Ask the course instructor to provision it.',
                          ),
                        ),
                      );
                    }
                  } on StateError catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error.message)));
                    }
                  }
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  side: const BorderSide(color: AppColors.amaMaroon),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Class Chat',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.amaMaroon,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 2. FACULTY VIEW: Create Classes & Add Students by 11-Digit USN
// ============================================================================
class _FacultyClassesView extends StatelessWidget {
  const _FacultyClassesView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScheduleCubit, ScheduleState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Faculty Action Header
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Faculty Class Manager',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Create sections & enroll students via USN',
                          maxLines: 2,
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _showAddClassDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.amaMaroon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Add Class', maxLines: 1, softWrap: false),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // List of Classes Managed by Faculty
            ...state.courses.map((course) => _FacultyClassCard(course: course)),
          ],
        );
      },
    );
  }

  void _showAddClassDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final sectionCtrl = TextEditingController(text: 'BSIT 3B');
    final roomCtrl = TextEditingController(text: 'Computer Lab 1');
    String selectedDay = 'Thu';
    bool isOnCampus = true;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create New Class'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Subject Code (e.g. IT3205)',
                  ),
                ),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Subject Title'),
                ),
                TextField(
                  controller: sectionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Section (e.g. BSIT 3B)',
                  ),
                ),
                TextField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Room or Virtual Link',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedDay,
                  decoration: const InputDecoration(labelText: 'Day of Week'),
                  items: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedDay = val);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('On-Campus Session'),
                  value: isOnCampus,
                  activeThumbColor: AppColors.amaMaroon,
                  onChanged: (val) => setDialogState(() => isOnCampus = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amaMaroon,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (codeCtrl.text.isEmpty || titleCtrl.text.isEmpty) return;
                final authState = context.read<AuthCubit>().state;
                if (authState is! Authenticated) return;
                await context.read<ScheduleCubit>().addClass(
                  ClassCourseModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    subjectCode: codeCtrl.text.trim(),
                    subjectTitle: titleCtrl.text.trim(),
                    section: sectionCtrl.text.trim(),
                    dayOfWeek: selectedDay,
                    timeSlot: '01:00 PM - 04:00 PM',
                    isOnCampus: isOnCampus,
                    roomOrLink: roomCtrl.text.trim(),
                    professorName: authState.user.fullName,
                    professorDept: authState.user.department,
                    consultationHours: 'Thu 01:00 PM - 03:00 PM',
                    joinCode: 'AMA-${DateTime.now().second + 100}',
                    enrolledUsns: const [],
                  ),
                );
                if (!context.mounted) return;
                Navigator.pop(dialogCtx);
              },
              child: const Text('Save Class'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FacultyClassCard extends StatelessWidget {
  final ClassCourseModel course;
  const _FacultyClassCard({required this.course});

  void _showEnrolledRosterSheet(BuildContext context, String courseId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: BlocBuilder<ScheduleCubit, ScheduleState>(
            builder: (ctx, state) {
              final liveCourse = state.courses.firstWhere(
                (c) => c.id == courseId,
                orElse: () => course,
              );

              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${liveCourse.subjectCode} • ${liveCourse.section}',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.amaMaroon,
                                  ),
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Enrolled Students (${liveCourse.enrolledUsns.length})',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _showEnrollUsnDialog(context, liveCourse);
                          },
                          icon: const Icon(Icons.person_add_alt_1, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Enroll', maxLines: 1, softWrap: false),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.amaMaroon,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    if (liveCourse.enrolledUsns.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No USNs enrolled in this section yet.',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.42,
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: liveCourse.enrolledUsns.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            final usn = liveCourse.enrolledUsns[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 15,
                                    backgroundColor: AppColors.amaMaroonLight,
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.amaMaroon,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'USN: $usn',
                                            maxLines: 1,
                                            softWrap: false,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Verified ${liveCourse.section} Student',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove USN',
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 20,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () {
                                      context
                                          .read<ScheduleCubit>()
                                          .removeStudentFromClass(
                                            liveCourse.id,
                                            usn,
                                          );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${course.subjectCode} • ${course.section}',
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.amaMaroon,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Code: ${course.joinCode}',
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            course.subjectTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            '${course.dayOfWeek} • ${course.timeSlot} • ${course.roomOrLink}',
            style: TextStyle(fontSize: 12.5, color: Colors.grey[700]),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showEnrolledRosterSheet(context, course.id),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.groups,
                          size: 18,
                          color: AppColors.successGreen,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${course.enrolledUsns.length} Students Enrolled',
                              maxLines: 1,
                              softWrap: false,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.successGreen,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.successGreen,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _showEnrollUsnDialog(context, course),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amaMaroonLight,
                  foregroundColor: AppColors.amaMaroon,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.person_add_alt_1, size: 17),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Enroll USN',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEnrollUsnDialog(BuildContext context, ClassCourseModel course) {
    final usnCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Enroll Student (${course.section})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: usnCtrl,
              keyboardType: TextInputType.number,
              maxLength: 11,
              decoration: const InputDecoration(
                labelText: '11-Digit Student USN',
                hintText: 'e.g. 23001234567',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Current Roster (${course.enrolledUsns.length}):',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: course.enrolledUsns
                  .map(
                    (usn) => Chip(
                      label: Text(usn, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.amaMaroon,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (usnCtrl.text.trim().length == 11) {
                context.read<ScheduleCubit>().enrollStudentByUsn(
                  course.id,
                  usnCtrl.text,
                );
                Navigator.pop(dialogCtx);
              }
            },
            child: const Text('Add USN'),
          ),
        ],
      ),
    );
  }
}
