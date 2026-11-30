import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../../../navigation/cubit/nav_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/models/app_user_model.dart';

class SchoolPageData {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color bannerColor;
  final String location;
  final String officeHours;
  final String description;
  final bool isRegistrar;

  const SchoolPageData({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.bannerColor,
    required this.location,
    required this.officeHours,
    required this.description,
    this.isRegistrar = false,
  });

  SchoolPageData copyWith({
    String? name,
    String? category,
    String? location,
    String? officeHours,
    String? description,
  }) {
    return SchoolPageData(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      icon: icon,
      iconColor: iconColor,
      bgColor: bgColor,
      bannerColor: bannerColor,
      location: location ?? this.location,
      officeHours: officeHours ?? this.officeHours,
      description: description ?? this.description,
      isRegistrar: isRegistrar,
    );
  }
}

class SchoolPageScreen extends StatefulWidget {
  final SchoolPageData page;

  const SchoolPageScreen({super.key, required this.page});

  @override
  State<SchoolPageScreen> createState() => _SchoolPageScreenState();
}

class _SchoolPageScreenState extends State<SchoolPageScreen> {
  bool _isFollowRequestPending = false;

  Future<void> _toggleFollow(String uid) async {
    if (_isFollowRequestPending) return;
    setState(() => _isFollowRequestPending = true);
    final reference = FirebaseFirestore.instance
        .collection('campusPages')
        .doc(widget.page.id)
        .collection('followers')
        .doc(uid);
    try {
      final snapshot = await reference.get();
      if (snapshot.exists) {
        await reference.delete();
      } else {
        await reference.set({
          'uid': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Could not update page follow.'),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isFollowRequestPending = false);
    }
  }

  Future<void> _publishPagePost(AppUserModel user) async {
    final controller = TextEditingController();
    final content = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Post to ${widget.page.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 5,
          maxLength: 10000,
          decoration: const InputDecoration(
            hintText: 'Write an official page advisory...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Publish'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || content.isEmpty || !mounted) return;
    try {
      await FirebaseFirestore.instance.collection('posts').add({
        'authorUid': user.uid,
        'authorName': user.fullName,
        'authorRole': user.role.name,
        'roleText': user.sectionOrTitle,
        'department': user.department,
        'departmentTag': user.department,
        'content': content,
        'isOfficialAdvisory': true,
        'pageId': widget.page.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Could not publish page advisory.'),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    }
  }

  Future<void> _editPageDetails(SchoolPageData page) async {
    final name = TextEditingController(text: page.name);
    final category = TextEditingController(text: page.category);
    final location = TextEditingController(text: page.location);
    final officeHours = TextEditingController(text: page.officeHours);
    final description = TextEditingController(text: page.description);
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit campus page'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (label, controller) in [
                  ('Page name', name),
                  ('Category', category),
                  ('Location', location),
                  ('Office hours', officeHours),
                ])
                  TextFormField(
                    controller: controller,
                    decoration: InputDecoration(labelText: label),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'This field is required.'
                        : null,
                  ),
                TextFormField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a short description.'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                await FirebaseFirestore.instance
                    .collection('campusPages')
                    .doc(page.id)
                    .set({
                      'name': name.text.trim(),
                      'category': category.text.trim(),
                      'location': location.text.trim(),
                      'officeHours': officeHours.text.trim(),
                      'description': description.text.trim(),
                      'updatedAt': FieldValue.serverTimestamp(),
                    }, SetOptions(merge: true));
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, true);
                }
              } on FirebaseException catch (error) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        error.message ?? 'Could not save page details.',
                      ),
                      backgroundColor: Colors.red.shade800,
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    name.dispose();
    category.dispose();
    location.dispose();
    officeHours.dispose();
    description.dispose();
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Campus page details updated.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageReference = FirebaseFirestore.instance
        .collection('campusPages')
        .doc(widget.page.id);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: pageReference.snapshots(),
      builder: (context, pageSnapshot) {
        if (pageSnapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.page.name)),
            body: Center(
              child: Text(
                'Could not load campus page: ${pageSnapshot.error}',
                style: TextStyle(color: Colors.red.shade800),
              ),
            ),
          );
        }
        final pageData = pageSnapshot.data?.data();
        final page = widget.page.copyWith(
          name: pageData?['name'] as String?,
          category: pageData?['category'] as String?,
          location: pageData?['location'] as String?,
          officeHours: pageData?['officeHours'] as String?,
          description: pageData?['description'] as String?,
        );
        final uid = FirebaseAuth.instance.currentUser?.uid;
        final follows = FirebaseFirestore.instance
            .collection('campusPages')
            .doc(widget.page.id)
            .collection('followers');
        final userFollow = uid == null ? null : follows.doc(uid).snapshots();
        final authState = context.watch<AuthCubit>().state;
        final user = authState is Authenticated ? authState.user : null;
        final canPublish =
            user != null &&
            (user.role == UserRole.faculty || user.role == UserRole.registrar);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.amaMaroon,
            foregroundColor: Colors.white,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                page.name,
                maxLines: 1,
                softWrap: false,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                children: [
                  // 1. Facebook-Style Cover Banner + Overlapping Avatar & Follow Button
                  Container(
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 184,
                          child: Stack(
                            children: [
                              // Cover Photo Area
                              Container(
                                height: 130,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      page.bannerColor,
                                      AppColors.amaMaroon,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 24),
                                    child: Icon(
                                      page.icon,
                                      size: 84,
                                      color: Colors.white.withValues(
                                        alpha: 0.15,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Overlapping Circular Avatar
                              Positioned(
                                top: 84,
                                left: 16,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: CircleAvatar(
                                    radius: 40,
                                    backgroundColor: page.bgColor,
                                    child: Icon(
                                      page.icon,
                                      color: page.iconColor,
                                      size: 38,
                                    ),
                                  ),
                                ),
                              ),

                              // Follow / Following Button aligned with avatar baseline
                              Positioned(
                                top: 138,
                                right: 16,
                                height: 36,
                                child: userFollow == null
                                    ? const SizedBox.shrink()
                                    : StreamBuilder<
                                        DocumentSnapshot<Map<String, dynamic>>
                                      >(
                                        stream: userFollow,
                                        builder: (context, snapshot) {
                                          if (snapshot.hasError) {
                                            return ElevatedButton.icon(
                                              onPressed: null,
                                              icon: Icon(
                                                Icons.error_outline,
                                                size: 17,
                                              ),
                                              label: Text('Unavailable'),
                                            );
                                          }
                                          final isFollowing =
                                              snapshot.data?.exists ?? false;
                                          return ElevatedButton.icon(
                                            onPressed: _isFollowRequestPending
                                                ? null
                                                : () => _toggleFollow(uid!),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: isFollowing
                                                  ? AppColors.amaMaroonLight
                                                  : AppColors.amaMaroon,
                                              foregroundColor: isFollowing
                                                  ? AppColors.amaMaroon
                                                  : Colors.white,
                                              elevation: 0,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 14,
                                                    vertical: 0,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                            ),
                                            icon: Icon(
                                              isFollowing
                                                  ? Icons.check
                                                  : Icons.add,
                                              size: 17,
                                            ),
                                            label: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                isFollowing
                                                    ? 'Following'
                                                    : 'Follow Page',
                                                maxLines: 1,
                                                softWrap: false,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                              ),
                            ],
                          ),
                        ),

                        // Office / Organization Name & Verified Badge
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      page.name,
                                      style: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified,
                                    color: AppColors.amaMaroon,
                                    size: 20,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              StreamBuilder<
                                QuerySnapshot<Map<String, dynamic>>
                              >(
                                stream: follows.snapshots(),
                                builder: (context, snapshot) {
                                  if (snapshot.hasError) {
                                    return Text(
                                      'Follower count unavailable: ${snapshot.error}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.red.shade800,
                                      ),
                                    );
                                  }
                                  return Text(
                                    '${page.category} • ${snapshot.data?.docs.length ?? 0} Students & Faculty following',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              Text(
                                page.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // 2. About & Campus Location Card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Office & Campus Information',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                page.location,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 18,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                page.officeHours,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            ),
                          ],
                        ),
                        // Direct shortcut to Registrar Tab if user opened the Registrar Page
                        if (canPublish)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _editPageDetails(page),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Edit page details'),
                            ),
                          ),
                        if (page.isRegistrar) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 42,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                context.read<NavCubit>().setTab(3);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.amaMaroon,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              icon: const Icon(
                                Icons.description_outlined,
                                size: 18,
                              ),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Request TOR / Certificate of Grades',
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 3. Official Announcements Feed for this Page
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pinned & Recent Advisories',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey[800],
                            ),
                          ),
                        ),
                        if (canPublish)
                          TextButton.icon(
                            onPressed: () => _publishPagePost(user),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Post'),
                          ),
                      ],
                    ),
                  ),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('posts')
                        .where('pageId', isEqualTo: page.id)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            'Could not load page advisories: ${snapshot.error}',
                            style: TextStyle(color: Colors.red.shade800),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(14),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final documents =
                          snapshot.data?.docs.toList(growable: true) ?? [];
                      documents.sort((a, b) {
                        final aTime = a.data()['createdAt'];
                        final bTime = b.data()['createdAt'];
                        final aDate = aTime is Timestamp
                            ? aTime.toDate()
                            : DateTime.fromMillisecondsSinceEpoch(0);
                        final bDate = bTime is Timestamp
                            ? bTime.toDate()
                            : DateTime.fromMillisecondsSinceEpoch(0);
                        return bDate.compareTo(aDate);
                      });
                      if (documents.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 18,
                          ),
                          child: Text('No advisories have been posted yet.'),
                        );
                      }
                      return Column(
                        children: documents.map((document) {
                          final data = document.data();
                          final createdAt = data['createdAt'];
                          final dateLabel = createdAt is Timestamp
                              ? createdAt
                                    .toDate()
                                    .toLocal()
                                    .toString()
                                    .substring(0, 16)
                              : 'Just posted';
                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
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
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: page.bgColor,
                                      child: Icon(
                                        page.icon,
                                        color: page.iconColor,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            data['authorName'] as String? ??
                                                page.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            dateLabel,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  data['content'] as String? ?? '',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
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
