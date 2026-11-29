import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/nav_cubit.dart';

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
  final int initialFollowers;
  final bool isRegistrar;
  final List samplePosts;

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
    required this.initialFollowers,
    this.isRegistrar = false,
    required this.samplePosts,
  });
}

class SchoolPageScreen extends StatefulWidget {
  final SchoolPageData page;

  const SchoolPageScreen({super.key, required this.page});

  @override
  State<SchoolPageScreen> createState() => _SchoolPageScreenState();
}

class _SchoolPageScreenState extends State<SchoolPageScreen> {
  bool _isFollowing = true;

  @override
  Widget build(BuildContext context) {
    final followers = widget.page.initialFollowers + (_isFollowing ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.amaMaroon,
        foregroundColor: Colors.white,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            widget.page.name,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                                  widget.page.bannerColor,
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
                                  widget.page.icon,
                                  size: 84,
                                  color: Colors.white.withValues(alpha: 0.15),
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
                                backgroundColor: widget.page.bgColor,
                                child: Icon(
                                  widget.page.icon,
                                  color: widget.page.iconColor,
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
                            child: ElevatedButton.icon(
                              onPressed: () {
                                setState(() => _isFollowing = !_isFollowing);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isFollowing
                                    ? AppColors.amaMaroonLight
                                    : AppColors.amaMaroon,
                                foregroundColor: _isFollowing
                                    ? AppColors.amaMaroon
                                    : Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 0,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              icon: Icon(
                                _isFollowing ? Icons.check : Icons.add,
                                size: 17,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _isFollowing ? 'Following' : 'Follow Page',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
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
                                  widget.page.name,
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
                          Text(
                            '${widget.page.category} • $followers Students & Faculty following',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.page.description,
                            style: const TextStyle(fontSize: 14, height: 1.4),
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
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
                            widget.page.location,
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
                            widget.page.officeHours,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                      ],
                    ),
                    // Direct shortcut to Registrar Tab if user opened the Registrar Page
                    if (widget.page.isRegistrar) ...[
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
                            padding: const EdgeInsets.symmetric(horizontal: 12),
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Text(
                  'Pinned & Recent Advisories',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.grey[800],
                  ),
                ),
              ),

              ...widget.page.samplePosts.map(
                (post) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                            backgroundColor: widget.page.bgColor,
                            child: Icon(
                              widget.page.icon,
                              color: widget.page.iconColor,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.page.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  post['time'] ?? 'Recently',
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
                        post['body'] ?? '',
                        style: const TextStyle(fontSize: 14, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}