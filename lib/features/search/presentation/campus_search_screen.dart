import 'package:ama_capstone_project_01/features/schedule/cubit/schedule_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/nav_cubit.dart';
import '../../feed/cubit/feed_cubit.dart';

class CampusSearchScreen extends StatefulWidget {
  const CampusSearchScreen({super.key});

  @override
  State<CampusSearchScreen> createState() => _CampusSearchScreenState();
}

class _CampusSearchScreenState extends State<CampusSearchScreen> {
  final TextEditingController _queryCtrl = TextEditingController();
  String _selectedScope = 'All';

  static const List _campusOffices = [
    {
      'name': 'Office of the Registrar',
      'subtitle': 'Admin Window 1 & 2 • TOR, COE, Clearance',
      'icon': Icons.account_balance,
      'tabIndex': 3,
    },
    {
      'name': "Dean's Office (CCS)",
      'subtitle': '2nd Floor Faculty Room • BSIT, BSCS, BSCpE',
      'icon': Icons.school,
      'tabIndex': 0,
    },
    {
      'name': 'Supreme Student Council (SSC)',
      'subtitle': 'Student Government • Campus Events',
      'icon': Icons.groups,
      'tabIndex': 0,
    },
    {
      'name': 'JPCS – AMA Cavite',
      'subtitle': 'Junior Philippine Computer Society • Hackathons',
      'icon': Icons.laptop_mac,
      'tabIndex': 0,
    },
    {
      'name': 'Guidance & Counseling',
      'subtitle': 'Good Moral Certificate & Student Support',
      'icon': Icons.favorite,
      'tabIndex': 0,
    },
  ];

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _queryCtrl.text.trim().toLowerCase();
    final posts = context.watch<FeedCubit>().state.posts;
    final courses = context.watch<ScheduleCubit>().state.courses;

    final matchedOffices = _campusOffices.where((office) {
      if (_selectedScope != 'All' && _selectedScope != 'Offices') return false;
      if (query.isEmpty) return true;
      return office['name'].toString().toLowerCase().contains(query) ||
          office['subtitle'].toString().toLowerCase().contains(query);
    }).toList();

    final matchedCourses = courses.where((course) {
      if (_selectedScope != 'All' && _selectedScope != 'Classes') return false;
      if (query.isEmpty) return true;
      return course.subjectCode.toLowerCase().contains(query) ||
          course.subjectTitle.toLowerCase().contains(query) ||
          course.professorName.toLowerCase().contains(query) ||
          course.section.toLowerCase().contains(query);
    }).toList();

    final matchedPosts = posts.where((post) {
      if (_selectedScope != 'All' && _selectedScope != 'Posts') return false;
      if (query.isEmpty) return true;
      return post.author.toLowerCase().contains(query) ||
          post.content.toLowerCase().contains(query) ||
          post.departmentTag.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.amaMaroon,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextField(
            controller: _queryCtrl,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            cursorColor: Colors.white,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search posts, subjects, profs, or offices...',
              hintStyle: const TextStyle(color: Colors.white70, fontSize: 14),
              border: InputBorder.none,
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white70),
                      onPressed: () {
                        _queryCtrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              // Search Scope Filter Chips
              Container(
                color: Colors.white,
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  children: ['All', 'Offices', 'Classes', 'Posts'].map((scope) {
                    final isSelected = _selectedScope == scope;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(scope),
                        selected: isSelected,
                        showCheckmark: false,
                        selectedColor: AppColors.amaMaroon,
                        backgroundColor: const Color(0xFFF0F2F5),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedScope = scope),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Search Results List
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    if (matchedOffices.isNotEmpty) ...[
                      const _SectionTitle('Official Campus Offices & Orgs'),
                      ...matchedOffices.map(
                        (office) => Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.amaMaroonLight,
                              child: Icon(
                                office['icon'] as IconData,
                                color: AppColors.amaMaroon,
                              ),
                            ),
                            title: Text(
                              office['name'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              office['subtitle'] as String,
                              style: const TextStyle(fontSize: 12),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.read<NavCubit>().setTab(
                                office['tabIndex'] as int,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                    if (matchedCourses.isNotEmpty) ...[
                      const _SectionTitle('Classes & Faculty'),
                      ...matchedCourses.map(
                        (course) => Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFE3F2FD),
                              child: Icon(
                                Icons.menu_book,
                                color: AppColors.virtualBlue,
                              ),
                            ),
                            title: Text(
                              '${course.subjectCode} • ${course.subjectTitle}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              '${course.professorName} • ${course.section} (${course.dayOfWeek})',
                              style: const TextStyle(fontSize: 12),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.read<NavCubit>().setTab(1);
                            },
                          ),
                        ),
                      ),
                    ],
                    if (matchedPosts.isNotEmpty) ...[
                      const _SectionTitle('Campus Feed Posts'),
                      ...matchedPosts.map(
                        (post) => Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: post.avatarBgColor,
                              child: Text(
                                post.avatarLetter,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(
                              post.author,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              post.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              context.read<NavCubit>().setTab(0);
                            },
                          ),
                        ),
                      ),
                    ],
                    if (matchedOffices.isEmpty &&
                        matchedCourses.isEmpty &&
                        matchedPosts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 48),
                        child: Center(
                          child: Text(
                            'No campus results found for "${_queryCtrl.text}"',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12.5,
          color: Colors.grey[700],
        ),
      ),
    );
  }
}
