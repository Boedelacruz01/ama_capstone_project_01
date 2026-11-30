import 'package:ama_capstone_project_01/features/schedule/cubit/schedule_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/nav_cubit.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/models/app_user_model.dart';
import '../../chats/cubit/chat_cubit.dart';
import '../../chats/models/chat_models.dart';
import '../../registrar/cubit/registrar_cubit.dart';
import '../../registrar/models/registrar_models.dart';
import '../cubit/feed_cubit.dart';
import 'school_page_screen.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  static const List<SchoolPageData> _officialPages = [
    SchoolPageData(
      id: 'registrar',
      name: 'Office of the Registrar',
      category: 'Official Campus Office',
      icon: Icons.account_balance,
      iconColor: Color(0xFF2979FF),
      bgColor: Color(0xFFE3F2FD),
      bannerColor: Color(0xFF1565C0),
      location: 'Admin Window 1 & 2, Ara Vista Campus, Gen. Trias',
      officeHours: 'Mon – Sat • 8:00 AM – 5:00 PM',
      description:
          'Official updates on enrollment schedules, trimester clearance, Transcript of Records (TOR), and Certificate of Grades.',
      isRegistrar: true,
    ),
    SchoolPageData(
      id: 'deans_office',
      name: "Dean's Office (CCS)",
      category: 'Academic Department',
      icon: Icons.school,
      iconColor: Color(0xFFFFB300),
      bgColor: Color(0xFFFFF8E1),
      bannerColor: Color(0xFFEF6C00),
      location: '2nd Floor, Faculty Room, AMA College Cavite',
      officeHours: 'Mon – Fri • 8:00 AM – 5:00 PM',
      description:
          'College of Computer Studies (BSIT, BSCS, BSCpE) academic advisories, thesis/capstone defense schedules, and OJT endorsements.',
    ),
    SchoolPageData(
      id: 'ssc',
      name: 'Supreme Student Council',
      category: 'Student Government',
      icon: Icons.groups,
      iconColor: Color(0xFF43A047),
      bgColor: Color(0xFFE8F5E9),
      bannerColor: Color(0xFF2E7D32),
      location: 'Student Affairs & Activity Area, Ara Vista',
      officeHours: 'On-Campus Days • 9:00 AM – 4:00 PM',
      description:
          'Official student body announcements, campus events, intramurals, and student welfare concerns at AMA Cavite.',
    ),
    SchoolPageData(
      id: 'jpcs',
      name: 'JPCS – AMA Cavite',
      category: 'Student Organization',
      icon: Icons.laptop_mac,
      iconColor: Color(0xFF5E35B1),
      bgColor: Color(0xFFEDE7F6),
      bannerColor: Color(0xFF4527A0),
      location: 'Computer Lab Wing, AMA College Cavite',
      officeHours: 'Thu & Fri • 1:00 PM – 5:00 PM',
      description:
          'Junior Philippine Computer Society – AMA Cavite Chapter. Coding bootcamps, hackathons, and tech seminars.',
    ),
    SchoolPageData(
      id: 'guidance',
      name: 'Guidance & Counseling',
      category: 'Student Support Office',
      icon: Icons.favorite,
      iconColor: Color(0xFFE91E63),
      bgColor: Color(0xFFFCE4EC),
      bannerColor: Color(0xFFC2185B),
      location: 'Ground Floor, Student Services Wing',
      officeHours: 'Mon – Fri • 8:00 AM – 5:00 PM',
      description:
          'Confidential student counseling, career placement seminars, Good Moral Certificate endorsements, and mental wellness support.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final AppUserModel? currentUser = authState is Authenticated
            ? authState.user
            : null;

        final userDept = currentUser?.department ?? 'BSIT';
        final deptChipLabel = '$userDept Dept';
        final dynamicFilters = [
          'All Campus',
          'Official Advisories',
          deptChipLabel,
          'Student Orgs',
        ];

        return BlocBuilder<FeedCubit, FeedState>(
          builder: (context, feedState) {
            final activeFilter =
                dynamicFilters.contains(feedState.selectedFilter)
                ? feedState.selectedFilter
                : 'All Campus';

            final filteredPosts = feedState.posts.where((post) {
              if (activeFilter == 'Official Advisories') {
                return post.isOfficialAdvisory;
              }
              if (activeFilter == deptChipLabel) {
                return post.departmentTag.contains(userDept) ||
                    post.departmentTag == 'BSIT Dept';
              }
              if (activeFilter == 'Student Orgs') {
                return post.departmentTag == 'Student Orgs';
              }
              return true;
            }).toList();

            return CustomScrollView(
              slivers: [
                if (feedState.errorMessage != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        feedState.errorMessage!,
                        style: TextStyle(color: Colors.red[800]),
                      ),
                    ),
                  ),
                // 1. Official School Pages Bar
                SliverToBoxAdapter(
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _officialPages.map((page) {
                        return Expanded(
                          child: _OfficialPageCircle(
                            page: page,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SchoolPageScreen(page: page),
                                ),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // 2. Role-Specific Quick Dashboard Card (Different for Student, Faculty, Registrar!)
                if (currentUser != null)
                  SliverToBoxAdapter(
                    child: _RoleOverviewBanner(user: currentUser),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // 3. Role-Aware Post Composer Card
                if (currentUser != null)
                  SliverToBoxAdapter(
                    child: _PostComposerCard(user: currentUser),
                  ),

                // 4. Dynamic Department & Topic Filter Chips
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 54,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      itemCount: dynamicFilters.length,
                      itemBuilder: (context, index) {
                        final label = dynamicFilters[index];
                        final isSelected = activeFilter == label;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: isSelected,
                            showCheckmark: false,
                            onSelected: (_) =>
                                context.read<FeedCubit>().selectFilter(label),
                            selectedColor: AppColors.amaMaroon,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.amaMaroon
                                    : const Color(0xFFDADCE0),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // 5. Dynamic Campus Feed
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index == filteredPosts.length) {
                      return const SizedBox(height: 16);
                    }
                    final post = filteredPosts[index];
                    final viewerRole = currentUser?.role ?? UserRole.student;
                    final viewerId = currentUser?.uid ?? 'guest';

                    return _CampusPostCard(
                      post: post,
                      viewerRole: viewerRole,
                      viewerId: viewerId,
                    );
                  }, childCount: filteredPosts.length + 1),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// Role-Differentiated Overview Card at Top of Dashboard
// ============================================================================
class _RoleOverviewBanner extends StatelessWidget {
  final AppUserModel user;
  const _RoleOverviewBanner({required this.user});

  @override
  Widget build(BuildContext context) {
    final scheduleState = context.watch<ScheduleCubit>().state;
    final registrarState = context.watch<RegistrarCubit>().state;

    if (user.role == UserRole.faculty) {
      final totalStudents = scheduleState.courses.fold<int>(
        0,
        (total, course) => total + course.enrolledUsns.length,
      );

      return _DashboardHighlightCard(
        badgeText: 'FACULTY WORKSPACE',
        title: 'Welcome, ${user.fullName}',
        subtitle:
            '${scheduleState.courses.length} Active Classes • $totalStudents Enrolled USNs',
        actionLabel: 'Manage Classes',
        icon: Icons.co_present,
        onActionTap: () => context.read<NavCubit>().setTab(1),
      );
    }

    if (user.role == UserRole.registrar) {
      final pendingCount = registrarState.requests
          .where((r) => r.status != RequestStatus.claimed)
          .length;

      return _DashboardHighlightCard(
        badgeText: 'REGISTRAR ADMIN',
        title: '${registrarState.totalCampusStudents} Verified Campus USNs',
        subtitle: '$pendingCount Document Requests waiting in queue',
        actionLabel: 'Open Queue',
        icon: Icons.admin_panel_settings,
        onActionTap: () => context.read<NavCubit>().setTab(3),
      );
    }

    // Student View
    final readyDocs = registrarState.requests
        .where((r) => r.status == RequestStatus.readyForPickup)
        .length;
    final nextClass = scheduleState.courses.isNotEmpty
        ? '${scheduleState.courses.first.subjectCode} (${scheduleState.courses.first.dayOfWeek})'
        : 'No classes today';

    return _DashboardHighlightCard(
      badgeText: 'USN ${user.usnOrEmployeeId}',
      title: 'Hi, ${user.fullName}',
      subtitle:
          'Next: $nextClass • $readyDocs Registrar doc ready for QR pickup',
      actionLabel: 'My Schedule',
      icon: Icons.school,
      onActionTap: () => context.read<NavCubit>().setTab(1),
    );
  }
}

class _DashboardHighlightCard extends StatelessWidget {
  final String badgeText;
  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData icon;
  final VoidCallback onActionTap;

  const _DashboardHighlightCard({
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.icon,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.amaMaroon, Color(0xFF9E193B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    badgeText,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.white70,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onActionTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.amaMaroon,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              textStyle: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(actionLabel, maxLines: 1, softWrap: false),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Role-Aware Post Composer (Photo, PDF File & Poll Attachments Enabled)
// ============================================================================
class _PostComposerCard extends StatefulWidget {
  final AppUserModel user;
  const _PostComposerCard({required this.user});

  @override
  State<_PostComposerCard> createState() => _PostComposerCardState();
}

class _PostComposerCardState extends State<_PostComposerCard> {
  final TextEditingController _postCtrl = TextEditingController();
  bool _isOfficialAdvisory = false;
  String? _selectedPhotoTitle;
  ({String name, String size})? _selectedPdf;
  PostPollModel? _draftPoll;

  @override
  void dispose() {
    _postCtrl.dispose();
    super.dispose();
  }

  void _openPhotoPickerSheet() {
    final customCtrl = TextEditingController();
    final presets = [
      'Ara Vista Computer Lab 2 Session',
      'JPCS Hackathon Team Registration Poster',
      'Capstone Title Defense Schedule Board',
      'AMAU Foundation Week Activity Photo',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
          ),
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
              const Text(
                'Attach Campus Photo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Select a campus snapshot or enter an image caption:',
                style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: customCtrl,
                      decoration: InputDecoration(
                        hintText: 'e.g. Lab Circuit Setup Photo',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF43A047),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      final label = customCtrl.text.trim();
                      if (label.isEmpty) return;
                      setState(() {
                        _selectedPhotoTitle = label;
                        _selectedPdf = null;
                        _draftPoll = null;
                      });
                      Navigator.pop(sheetCtx);
                    },
                    child: const Text('Attach'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...presets.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(
                      Icons.image,
                      color: Color(0xFF43A047),
                      size: 20,
                    ),
                  ),
                  title: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: const Icon(Icons.add_circle_outline, size: 20),
                  onTap: () {
                    setState(() {
                      _selectedPhotoTitle = item;
                      _selectedPdf = null;
                      _draftPoll = null;
                    });
                    Navigator.pop(sheetCtx);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openPdfPickerSheet() {
    final customPdfCtrl = TextEditingController();
    final samplePdfs = [
      (name: 'IT3201_Lab_Activity_Rubric.pdf', size: '420 KB'),
      (name: 'Capstone_Title_Routing_Slip.pdf', size: '315 KB'),
      (name: 'Registrar_Trimester_Clearance.pdf', size: '580 KB'),
      (name: 'JPCS_Hackathon_Guidelines.pdf', size: '640 KB'),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
          ),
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
              const Text(
                'Attach PDF Document',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose a campus PDF file or enter a document filename:',
                style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: customPdfCtrl,
                      decoration: InputDecoration(
                        hintText: 'e.g. Project_Proposal.pdf',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      var name = customPdfCtrl.text.trim();
                      if (name.isEmpty) return;
                      if (!name.toLowerCase().endsWith('.pdf')) {
                        name = '$name.pdf';
                      }
                      setState(() {
                        _selectedPdf = (name: name, size: '256 KB');
                        _selectedPhotoTitle = null;
                        _draftPoll = null;
                      });
                      Navigator.pop(sheetCtx);
                    },
                    child: const Text('Attach'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...samplePdfs.map(
                (doc) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFEBEE),
                    child: Icon(
                      Icons.picture_as_pdf,
                      color: Color(0xFFE53935),
                      size: 20,
                    ),
                  ),
                  title: Text(
                    doc.name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'PDF Document • ${doc.size}',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: const Icon(Icons.add_circle_outline, size: 20),
                  onTap: () {
                    setState(() {
                      _selectedPdf = doc;
                      _selectedPhotoTitle = null;
                      _draftPoll = null;
                    });
                    Navigator.pop(sheetCtx);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openPollCreatorSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _PollCreatorBottomSheet(
        initialQuestion: _draftPoll?.question ?? _postCtrl.text.trim(),
        initialOptions: _draftPoll?.options.map((o) => o.label).toList(),
        onAttachPoll: (poll) {
          setState(() {
            _draftPoll = poll;
            _selectedPhotoTitle = null;
            _selectedPdf = null;
          });
        },
      ),
    );
  }

  void _submitPost() {
    final hasAttachment =
        _selectedPhotoTitle != null ||
        _selectedPdf != null ||
        _draftPoll != null;

    if (_postCtrl.text.trim().isEmpty && !hasAttachment) return;

    context.read<FeedCubit>().createPost(
      user: widget.user,
      content: _postCtrl.text,
      isOfficialAdvisory: _isOfficialAdvisory,
      attachedPhotoTitle: _selectedPhotoTitle,
      attachedPdfName: _selectedPdf?.name,
      attachedPdfSize: _selectedPdf?.size,
      poll: _draftPoll,
    );

    _postCtrl.clear();
    setState(() {
      _isOfficialAdvisory = false;
      _selectedPhotoTitle = null;
      _selectedPdf = null;
      _draftPoll = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canPostAdvisory =
        widget.user.role == UserRole.faculty ||
        widget.user.role == UserRole.registrar;

    final hintText = switch (widget.user.role) {
      UserRole.student =>
        'Ask a question or post to ${widget.user.department}...',
      UserRole.faculty => 'Post a class update or official advisory...',
      UserRole.registrar => 'Broadcast an official Registrar notice...',
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: canPostAdvisory
                    ? AppColors.amaMaroon
                    : const Color(0xFF1976D2),
                child: Text(
                  widget.user.fullName.isNotEmpty
                      ? widget.user.fullName[0].toUpperCase()
                      : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _postCtrl,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13.5,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFEEEEEE),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: _submitPost,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.amaMaroon,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.send, size: 18),
              ),
            ],
          ),

          // Attached Photo / PDF / Poll Preview Chip in Composer
          if (_selectedPhotoTitle != null ||
              _selectedPdf != null ||
              _draftPoll != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.amaMaroonLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    _selectedPhotoTitle != null
                        ? Icons.image
                        : (_selectedPdf != null
                              ? Icons.picture_as_pdf
                              : Icons.poll),
                    size: 18,
                    color: AppColors.amaMaroon,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _selectedPhotoTitle != null
                            ? 'Photo: $_selectedPhotoTitle'
                            : (_selectedPdf != null
                                  ? 'PDF: ${_selectedPdf!.name} (${_selectedPdf!.size})'
                                  : 'Poll: ${_draftPoll!.question} (${_draftPoll!.options.length} options)'),
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.amaMaroon,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: AppColors.amaMaroon,
                    onPressed: () {
                      setState(() {
                        _selectedPhotoTitle = null;
                        _selectedPdf = null;
                        _draftPoll = null;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],

          // Faculty & Registrar Only: Require Student Receipt Acknowledgment Switch
          if (canPostAdvisory) ...[
            const SizedBox(height: 6),
            Material(
              color: Colors.white,
              child: SwitchListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                activeThumbColor: AppColors.successGreen,
                title: const FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Official Advisory (Require Student Acknowledgment)',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                value: _isOfficialAdvisory,
                onChanged: (val) => setState(() => _isOfficialAdvisory = val),
              ),
            ),
          ],

          const SizedBox(height: 6),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Row(
            children: [
              Expanded(
                child: _ComposerAction(
                  icon: Icons.image,
                  iconColor: const Color(0xFF43A047),
                  label: 'Photo',
                  onTap: _openPhotoPickerSheet,
                ),
              ),
              Expanded(
                child: _ComposerAction(
                  icon: Icons.picture_as_pdf,
                  iconColor: const Color(0xFFE53935),
                  label: 'PDF File',
                  onTap: _openPdfPickerSheet,
                ),
              ),
              Expanded(
                child: _ComposerAction(
                  icon: Icons.poll,
                  iconColor: const Color(0xFFFB8C00),
                  label: 'Poll',
                  onTap: _openPollCreatorSheet,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfficialPageCircle extends StatelessWidget {
  final SchoolPageData page;
  final VoidCallback onTap;

  const _OfficialPageCircle({required this.page, required this.onTap});

  String _shortLabel(String id) {
    switch (id) {
      case 'registrar':
        return 'Registrar';
      case 'deans_office':
        return "Dean's Office";
      case 'ssc':
        return 'SSC';
      case 'jpcs':
        return 'JPCS';
      case 'guidance':
        return 'Guidance';
      default:
        return page.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('campusPages')
          .doc(page.id)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Tooltip(
            message: 'Could not load page details: ${snapshot.error}',
            child: _circle(context, 'Unavailable'),
          );
        }
        final name = snapshot.data?.data()?['name'] as String?;
        return _circle(context, name ?? _shortLabel(page.id));
      },
    );
  }

  Widget _circle(BuildContext context, String label) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.amaMaroon, width: 1.5),
              ),
              child: CircleAvatar(
                backgroundColor: page.bgColor,
                radius: 23,
                child: Icon(page.icon, color: page.iconColor, size: 22),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposerAction extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ComposerAction({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      ),
      icon: Icon(icon, color: iconColor, size: 20),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

enum _PostMenuAction { copyText, delete }

class _CampusPostCard extends StatelessWidget {
  final CampusPostModel post;
  final UserRole viewerRole;
  final String viewerId;

  const _CampusPostCard({
    required this.post,
    required this.viewerRole,
    required this.viewerId,
  });

  void _openPdfPreviewDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.picture_as_pdf, color: Color(0xFFE53935)),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  post.attachedPdfName ?? 'Campus_Document.pdf',
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Uploaded by ${post.author}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'File Size: ${post.attachedPdfSize ?? '320 KB'} • Verified AMAU Campus Attachment',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const Divider(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'AMA Computer College Cavite — Official Attachment Preview.\n\n'
                'Offline cache enabled for low-bandwidth viewing.',
                style: TextStyle(fontSize: 12.5, height: 1.4),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openCommentsSheet(BuildContext context, String postId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _CommentsBottomSheet(postId: postId),
    );
  }

  Future<void> _handleShare(BuildContext context) async {
    final authState = context.read<AuthCubit>().state;
    final currentUser = authState is Authenticated ? authState.user : null;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                if (currentUser != null)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.amaMaroonLight,
                      child: Icon(Icons.repeat, color: AppColors.amaMaroon),
                    ),
                    title: const Text(
                      'Share Now to Campus Feed',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Repost this announcement to your feed',
                    ),
                    onTap: () {
                      context.read<FeedCubit>().createPost(
                        user: currentUser,
                        content:
                            'Shared from ${post.author}:\n"${post.content}"',
                        isOfficialAdvisory: false,
                      );
                      context.read<FeedCubit>().incrementShare(post.id);
                      Navigator.pop(sheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Shared to AMAU Campus Feed'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                if (currentUser != null)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE3F2FD),
                      child: Icon(Icons.send_rounded, color: Color(0xFF1565C0)),
                    ),
                    title: const Text(
                      'Send to Class Chat',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Forward to a class channel or consultation thread',
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _openClassChatPicker(context, currentUser);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _copyPostText(BuildContext context) async {
    final shareText =
        '[AMAU Connect • ${post.departmentTag}]\n'
        '${post.author} (${post.roleText}):\n'
        '"${post.content}"';
    await Clipboard.setData(ClipboardData(text: shareText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post text copied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmDeletePost(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this post?'),
        content: const Text(
          'This removes the post from the campus feed. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red[700]),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final feedCubit = context.read<FeedCubit>();
    final messenger = ScaffoldMessenger.of(context);
    await feedCubit.deletePost(post.id);
    if (!messenger.mounted) return;

    final error = feedCubit.state.errorMessage;
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Post deleted.')));
  }

  void _openClassChatPicker(BuildContext context, AppUserModel currentUser) {
    final allChannels = context.read<ChatCubit>().state.channels;
    final isStaff =
        currentUser.role == UserRole.faculty ||
        currentUser.role == UserRole.registrar;

    final availableChannels = isStaff
        ? allChannels
        : allChannels.where((ch) => ch.type != ChannelType.broadcast).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (pickerContext) {
        return SafeArea(
          child: Padding(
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
                const Text(
                  'Send to Class Chat',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose a channel to forward ${post.author}\'s post:',
                  style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: availableChannels.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final channel = availableChannels[index];
                      final channelIcon = switch (channel.type) {
                        ChannelType.broadcast => Icons.campaign,
                        ChannelType.classGroup => Icons.groups,
                        ChannelType.direct => Icons.person,
                      };

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppColors.amaMaroonLight,
                          child: Icon(
                            channelIcon,
                            color: AppColors.amaMaroon,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          channel.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          channel.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(
                          Icons.send,
                          size: 18,
                          color: AppColors.amaMaroon,
                        ),
                        onTap: () async {
                          final sent = await context
                              .read<ChatCubit>()
                              .forwardPostToChannel(
                                channelId: channel.id,
                                postAuthor: post.author,
                                postDepartmentTag: post.departmentTag,
                                postContent: post.content,
                              );
                          if (!context.mounted) return;
                          if (!sent) {
                            final error = context
                                .read<ChatCubit>()
                                .state
                                .dataError;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  error ?? 'Could not forward the post.',
                                ),
                              ),
                            );
                            return;
                          }
                          context.read<FeedCubit>().incrementShare(post.id);
                          Navigator.pop(pickerContext);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Sent to ${channel.title}'),
                              action: SnackBarAction(
                                label: 'View',
                                textColor: const Color(0xFFFFD54F),
                                onPressed: () =>
                                    context.read<NavCubit>().setTab(2),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shareSuffix = post.shares > 0 ? ' • ${post.shares} shares' : '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: post.avatarBgColor,
                child: Text(
                  post.avatarLetter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        post.author,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(post.roleIcon, size: 14, color: post.roleColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${post.roleText} • ${post.timeAgo}',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 12,
                                color: post.roleColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_PostMenuAction>(
                tooltip: 'Post options',
                icon: Icon(Icons.more_horiz, color: Colors.grey[600]),
                onSelected: (action) {
                  if (action == _PostMenuAction.copyText) {
                    _copyPostText(context);
                  } else {
                    _confirmDeletePost(context);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: _PostMenuAction.copyText,
                    child: Row(
                      children: [
                        Icon(Icons.copy_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Copy post text'),
                      ],
                    ),
                  ),
                  if (viewerRole != UserRole.student) ...[
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: _PostMenuAction.delete,
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 18,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Delete post',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post.content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Colors.black87,
            ),
          ),

          // Attached Photo Banner
          if (post.attachedPhotoTitle != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.photo_camera_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'CAMPUS PHOTO ATTACHMENT',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    post.attachedPhotoTitle!,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Attached PDF Document Card
          if (post.attachedPdfName != null) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _openPdfPreviewDialog(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCDD2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.picture_as_pdf,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              post.attachedPdfName!,
                              maxLines: 1,
                              softWrap: false,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${post.attachedPdfSize ?? '320 KB'} • Tap to preview PDF',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.visibility_outlined,
                      color: Color(0xFFE53935),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Interactive Votable Poll Card
          if (post.poll != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.poll!.question,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(post.poll!.options.length, (idx) {
                    final option = post.poll!.options[idx];
                    final total = post.poll!.totalVotes;
                    final double ratio = total == 0
                        ? 0.0
                        : (option.votes / total).clamp(0.0, 1.0);
                    final isSelected =
                        post.poll!.selectedIndexFor(viewerId) == idx;
                    final voteLabel =
                        '${option.votes} ${option.votes == 1 ? 'vote' : 'votes'}';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => context.read<FeedCubit>().voteOnPoll(
                          post.id,
                          idx,
                          voterId: viewerId,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.amaMaroonLight
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.amaMaroon
                                  : const Color(0xFFDADCE0),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    size: 18,
                                    color: isSelected
                                        ? AppColors.amaMaroon
                                        : Colors.grey[600],
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      option.label,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      voteLabel,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? AppColors.amaMaroon
                                            : Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey[200],
                                  color: isSelected
                                      ? AppColors.amaMaroon
                                      : const Color(0xFF90A4AE),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${post.poll!.totalVotes} ${post.poll!.totalVotes == 1 ? 'total vote' : 'total votes'} • Tap an option to vote',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(fontSize: 11.5, color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          if (post.isOfficialAdvisory) ...[
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: post.isAcknowledgedByMe
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF43A047),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () =>
                    context.read<FeedCubit>().toggleAcknowledge(post.id),
                icon: Icon(
                  post.isAcknowledgedByMe
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  size: 20,
                ),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    viewerRole == UserRole.student
                        ? (post.isAcknowledgedByMe
                              ? 'Receipt Acknowledged'
                              : 'Acknowledge Receipt')
                        : 'View Student Acknowledgment Logs',
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${post.likes} likes • ${post.comments} comments$shareSuffix',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                ),
              ),
              if (post.isOfficialAdvisory) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${post.acknowledgedCount} / ${post.totalStudents} Acknowledged',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Row(
            children: [
              Expanded(
                child: _PostActionButton(
                  icon: post.isLikedByMe
                      ? Icons.thumb_up
                      : Icons.thumb_up_alt_outlined,
                  label: 'Like',
                  color: post.isLikedByMe
                      ? AppColors.amaMaroon
                      : Colors.grey[700]!,
                  onTap: () => context.read<FeedCubit>().toggleLike(post.id),
                ),
              ),
              Expanded(
                child: _PostActionButton(
                  icon: Icons.chat_bubble_outline,
                  label: 'Comment',
                  color: Colors.grey[700]!,
                  onTap: () => _openCommentsSheet(context, post.id),
                ),
              ),
              Expanded(
                child: _PostActionButton(
                  icon: Icons.share_outlined,
                  label: 'Share',
                  color: Colors.grey[700]!,
                  onTap: () => _handleShare(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PostActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PostActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      ),
      icon: Icon(icon, size: 18, color: color),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// Keyboard-Safe Comments Bottom Sheet
// ============================================================================
class _CommentsBottomSheet extends StatefulWidget {
  final String postId;

  const _CommentsBottomSheet({required this.postId});

  @override
  State<_CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<_CommentsBottomSheet> {
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submitComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;

    final authState = context.read<AuthCubit>().state;
    final authorName = authState is Authenticated
        ? authState.user.fullName
        : 'AMAU Student';
    final roleLabel = authState is Authenticated
        ? authState.user.sectionOrTitle
        : 'Student';

    context.read<FeedCubit>().addComment(
      postId: widget.postId,
      authorName: authorName,
      roleLabel: roleLabel,
      content: text,
    );

    _commentCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.62,
          child: BlocBuilder<FeedCubit, FeedState>(
            builder: (context, state) {
              final post = state.posts.firstWhere((p) => p.id == widget.postId);
              final earlierCount = post.comments - post.commentsList.length;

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
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Comments (${post.comments})',
                              maxLines: 1,
                              softWrap: false,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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
                    child: post.commentsList.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                earlierCount > 0
                                    ? '$earlierCount earlier campus comments on this post.\nAdd your reply below!'
                                    : 'No comments yet. Start the discussion!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: post.commentsList.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final comment = post.commentsList[index];
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppColors.amaMaroonLight,
                                    child: Text(
                                      comment.authorName.isNotEmpty
                                          ? comment.authorName[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: AppColors.amaMaroon,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    comment.authorName,
                                                    maxLines: 1,
                                                    softWrap: false,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    '• ${comment.roleLabel}',
                                                    maxLines: 1,
                                                    softWrap: false,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          AppColors.amaMaroon,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            comment.content,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            comment.timeAgo,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentCtrl,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _submitComment(),
                            decoration: InputDecoration(
                              hintText: 'Write a comment...',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: _submitComment,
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
      ),
    );
  }
}

// ============================================================================
// Stateful Poll Creator Bottom Sheet (Preserves Input Across Keyboard Resizes)
// ============================================================================
class _PollCreatorBottomSheet extends StatefulWidget {
  final String initialQuestion;
  final List<String>? initialOptions;
  final ValueChanged<PostPollModel> onAttachPoll;

  const _PollCreatorBottomSheet({
    required this.initialQuestion,
    this.initialOptions,
    required this.onAttachPoll,
  });

  @override
  State<_PollCreatorBottomSheet> createState() =>
      _PollCreatorBottomSheetState();
}

class _PollCreatorBottomSheetState extends State<_PollCreatorBottomSheet> {
  late final TextEditingController _questionCtrl;
  late final List<TextEditingController> _optionCtrls;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _questionCtrl = TextEditingController(text: widget.initialQuestion);

    final seeds = widget.initialOptions;
    if (seeds != null && seeds.length >= 2) {
      _optionCtrls = seeds
          .map((label) => TextEditingController(text: label))
          .toList();
    } else {
      _optionCtrls = [TextEditingController(), TextEditingController()];
    }
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    for (final ctrl in _optionCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _fillSamplePoll() {
    setState(() {
      _validationError = null;
      _questionCtrl.text = 'Preferred schedule for IT3201 Virtual Lab makeup?';
      if (_optionCtrls.isNotEmpty) {
        _optionCtrls[0].text = 'Friday • 1:00 PM – 4:00 PM';
      }
      if (_optionCtrls.length > 1) {
        _optionCtrls[1].text = 'Saturday • 9:00 AM – 12:00 PM';
      }
    });
  }

  void _handleAttach() {
    final question = _questionCtrl.text.trim();
    final validOptions = _optionCtrls
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (question.isEmpty) {
      setState(() => _validationError = 'Please enter a poll question first.');
      return;
    }

    if (validOptions.length < 2) {
      setState(
        () => _validationError = 'Please fill in at least 2 poll options.',
      );
      return;
    }

    final poll = PostPollModel(
      question: question,
      options: List.generate(
        validOptions.length,
        (i) => PostPollOption(id: 'opt_$i', label: validOptions[i]),
      ),
    );

    widget.onAttachPoll(poll);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 16),
      child: SingleChildScrollView(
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
                const Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Create Campus Poll',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _fillSamplePoll,
                  icon: const Icon(Icons.auto_fix_high, size: 16),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Fill Sample', maxLines: 1, softWrap: false),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.amaMaroon,
                  ),
                ),
              ],
            ),
            if (_validationError != null) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _validationError!,
                  style: const TextStyle(
                    color: Color(0xFFC62828),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _questionCtrl,
              onChanged: (_) {
                if (_validationError != null) {
                  setState(() => _validationError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Poll Question',
                hintText: 'e.g. Preferred schedule for lab makeup?',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(_optionCtrls.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _optionCtrls[index],
                        onChanged: (_) {
                          if (_validationError != null) {
                            setState(() => _validationError = null);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Option ${index + 1}',
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    if (_optionCtrls.length > 2)
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () {
                          setState(() {
                            final removed = _optionCtrls.removeAt(index);
                            removed.dispose();
                          });
                        },
                      ),
                  ],
                ),
              );
            }),
            if (_optionCtrls.length < 4)
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _optionCtrls.add(TextEditingController());
                  });
                },
                icon: const Icon(Icons.add, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Add Option', maxLines: 1, softWrap: false),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.amaMaroon,
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amaMaroon,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _handleAttach,
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Attach Poll to Post',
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
    );
  }
}
