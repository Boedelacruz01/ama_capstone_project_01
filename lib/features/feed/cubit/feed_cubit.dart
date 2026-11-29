import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../../auth/models/app_user_model.dart';

class PostCommentModel extends Equatable {
  final String id;
  final String authorName;
  final String roleLabel;
  final String content;
  final String timeAgo;

  const PostCommentModel({
    required this.id,
    required this.authorName,
    required this.roleLabel,
    required this.content,
    required this.timeAgo,
  });

  @override
  List<Object?> get props => [id, authorName, roleLabel, content, timeAgo];
}

class PostPollOption extends Equatable {
  final String id;
  final String label;
  final int votes;

  const PostPollOption({
    required this.id,
    required this.label,
    this.votes = 0,
  });

  PostPollOption copyWith({
    String? label,
    int? votes,
  }) {
    return PostPollOption(
      id: id,
      label: label ?? this.label,
      votes: votes ?? this.votes,
    );
  }

  @override
  List<Object?> get props => [id, label, votes];
}

class PostPollModel extends Equatable {
  final String question;
  final List<PostPollOption> options;
  final Map<String, int>? _votesByVoter;

  const PostPollModel({
    required this.question,
    required this.options,
    Map<String, int>? votesByVoter,
  }) : _votesByVoter = votesByVoter;

  Map<String, int> get votesByVoter => _votesByVoter ?? const {};

  int get totalVotes => options.fold<int>(0, (sum, opt) => sum + opt.votes);

  int? selectedIndexFor(String voterId) => votesByVoter[voterId];

  PostPollModel copyWith({
    String? question,
    List<PostPollOption>? options,
    Map<String, int>? votesByVoter,
  }) {
    return PostPollModel(
      question: question ?? this.question,
      options: options ?? this.options,
      votesByVoter: votesByVoter ?? this.votesByVoter,
    );
  }

  @override
  List<Object?> get props => [question, options, votesByVoter];
}

class CampusPostModel extends Equatable {
  final String id;
  final String avatarLetter;
  final Color avatarBgColor;
  final String author;
  final String roleText;
  final Color roleColor;
  final IconData roleIcon;
  final String departmentTag;
  final String timeAgo;
  final String content;
  final bool isOfficialAdvisory;
  final int likes;
  final bool isLikedByMe;
  final int comments;
  final List<PostCommentModel> commentsList;
  final int shares;
  final int acknowledgedCount;
  final bool isAcknowledgedByMe;
  final int totalStudents;
  final String? attachedPhotoTitle;
  final String? attachedPdfName;
  final String? attachedPdfSize;
  final PostPollModel? poll;

  const CampusPostModel({
    required this.id,
    required this.avatarLetter,
    required this.avatarBgColor,
    required this.author,
    required this.roleText,
    required this.roleColor,
    required this.roleIcon,
    required this.departmentTag,
    required this.timeAgo,
    required this.content,
    this.isOfficialAdvisory = false,
    this.likes = 0,
    this.isLikedByMe = false,
    this.comments = 0,
    this.commentsList = const [],
    this.shares = 0,
    this.acknowledgedCount = 0,
    this.isAcknowledgedByMe = false,
    this.totalStudents = 50,
    this.attachedPhotoTitle,
    this.attachedPdfName,
    this.attachedPdfSize,
    this.poll,
  });

  CampusPostModel copyWith({
    int? likes,
    bool? isLikedByMe,
    int? comments,
    List<PostCommentModel>? commentsList,
    int? shares,
    int? acknowledgedCount,
    bool? isAcknowledgedByMe,
    PostPollModel? poll,
  }) {
    return CampusPostModel(
      id: id,
      avatarLetter: avatarLetter,
      avatarBgColor: avatarBgColor,
      author: author,
      roleText: roleText,
      roleColor: roleColor,
      roleIcon: roleIcon,
      departmentTag: departmentTag,
      timeAgo: timeAgo,
      content: content,
      isOfficialAdvisory: isOfficialAdvisory,
      likes: likes ?? this.likes,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      comments: comments ?? this.comments,
      commentsList: commentsList ?? this.commentsList,
      shares: shares ?? this.shares,
      acknowledgedCount: acknowledgedCount ?? this.acknowledgedCount,
      isAcknowledgedByMe: isAcknowledgedByMe ?? this.isAcknowledgedByMe,
      totalStudents: totalStudents,
      attachedPhotoTitle: attachedPhotoTitle,
      attachedPdfName: attachedPdfName,
      attachedPdfSize: attachedPdfSize,
      poll: poll ?? this.poll,
    );
  }

  @override
  List<Object?> get props => [
        id,
        author,
        content,
        isOfficialAdvisory,
        likes,
        isLikedByMe,
        comments,
        commentsList,
        shares,
        acknowledgedCount,
        isAcknowledgedByMe,
        attachedPhotoTitle,
        attachedPdfName,
        attachedPdfSize,
        poll,
      ];
}

class FeedState extends Equatable {
  final String selectedFilter;
  final List<CampusPostModel> posts;

  const FeedState({
    this.selectedFilter = 'All Campus',
    required this.posts,
  });

  FeedState copyWith({
    String? selectedFilter,
    List<CampusPostModel>? posts,
  }) {
    return FeedState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
      posts: posts ?? this.posts,
    );
  }

  @override
  List<Object?> get props => [selectedFilter, posts];
}

class FeedCubit extends Cubit<FeedState> {
  FeedCubit()
      : super(
          const FeedState(
            posts: [
              CampusPostModel(
                id: 'p1',
                avatarLetter: 'E',
                avatarBgColor: AppColors.amaMaroon,
                author: 'Engr. Mark Santos',
                roleText: 'CCS Faculty • Verified',
                roleColor: AppColors.amaMaroon,
                roleIcon: Icons.verified,
                departmentTag: 'BSIT Dept',
                timeAgo: '2 hours ago',
                content:
                    "Please be advised that tomorrow's on-campus laboratory sessions for BSIT 3A and 3B will be moved to Virtual Mode due to scheduled electrical maintenance in Ara Vista Village. Join via your class channels.\n\nClick 'Acknowledge Receipt' below so I know you've read this.",
                isOfficialAdvisory: true,
                likes: 45,
                comments: 12,
                acknowledgedCount: 42,
                totalStudents: 50,
              ),
              CampusPostModel(
                id: 'p2',
                avatarLetter: 'S',
                avatarBgColor: Color(0xFF607D8B),
                author: 'Sarah Delos Reyes',
                roleText: 'BSIT 3A • Student',
                roleColor: Color(0xFF1976D2),
                roleIcon: Icons.school,
                departmentTag: 'Student Orgs',
                timeAgo: '4 hours ago',
                content:
                    'Is anyone interested in forming a group for the upcoming JPCS Hackathon at Ara Vista Campus? Looking for 2 more Flutter or backend teammates!',
                isOfficialAdvisory: false,
                likes: 18,
                comments: 6,
              ),
              CampusPostModel(
                id: 'p3',
                avatarLetter: 'R',
                avatarBgColor: Color(0xFF1565C0),
                author: 'Office of the Registrar',
                roleText: 'Registrar Admin • AMA Cavite',
                roleColor: Color(0xFF1565C0),
                roleIcon: Icons.verified,
                departmentTag: 'Official Advisories',
                timeAgo: 'Yesterday',
                content:
                    'Midterm Exam Permits are now available for claiming at Window 1 & 2 (Ara Vista Campus). Ensure your trimester clearance is verified before queuing.',
                isOfficialAdvisory: true,
                likes: 84,
                comments: 9,
                acknowledgedCount: 310,
                totalStudents: 400,
              ),
            ],
          ),
        );

  void selectFilter(String filter) {
    emit(state.copyWith(selectedFilter: filter));
  }

  void createPost({
    required AppUserModel user,
    required String content,
    required bool isOfficialAdvisory,
    String? attachedPhotoTitle,
    String? attachedPdfName,
    String? attachedPdfSize,
    PostPollModel? poll,
  }) {
    final trimmed = content.trim();
    final hasAttachment = attachedPhotoTitle != null ||
        attachedPdfName != null ||
        poll != null;

    if (trimmed.isEmpty && !hasAttachment) return;

    final isStaff =
        user.role == UserRole.faculty || user.role == UserRole.registrar;

    final newPost = CampusPostModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      avatarLetter:
          user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'A',
      avatarBgColor:
          isStaff ? AppColors.amaMaroon : const Color(0xFF1976D2),
      author: user.fullName,
      roleText: user.sectionOrTitle,
      roleColor: isStaff ? AppColors.amaMaroon : const Color(0xFF1976D2),
      roleIcon: isStaff ? Icons.verified : Icons.school,
      departmentTag:
          user.department == 'BSIT' ? 'BSIT Dept' : 'All Campus',
      timeAgo: 'Just now',
      content: trimmed.isNotEmpty
          ? trimmed
          : (poll != null ? 'Campus Poll:' : 'Shared an attachment'),
      isOfficialAdvisory: isStaff && isOfficialAdvisory,
      likes: 0,
      comments: 0,
      commentsList: const [],
      shares: 0,
      acknowledgedCount: 0,
      totalStudents: 50,
      attachedPhotoTitle: attachedPhotoTitle,
      attachedPdfName: attachedPdfName,
      attachedPdfSize: attachedPdfSize,
      poll: poll,
    );

    emit(state.copyWith(posts: [newPost, ...state.posts]));
  }

  void voteOnPoll(
    String postId,
    int optionIndex, {
    String voterId = 'student',
  }) {
    final updated = state.posts.map((post) {
      final currentPoll = post.poll;
      if (post.id != postId || currentPoll == null) return post;
      if (optionIndex < 0 || optionIndex >= currentPoll.options.length) {
        return post;
      }

      final currentVotes = Map<String, int>.from(currentPoll.votesByVoter);
      final previousIndex = currentVotes[voterId];
      if (previousIndex == optionIndex) return post;

      final nextOptions = List<PostPollOption>.generate(
        currentPoll.options.length,
        (idx) {
          final opt = currentPoll.options[idx];
          if (idx == previousIndex) {
            return opt.copyWith(votes: (opt.votes - 1).clamp(0, 999999));
          }
          if (idx == optionIndex) {
            return opt.copyWith(votes: opt.votes + 1);
          }
          return opt;
        },
      );

      currentVotes[voterId] = optionIndex;

      return post.copyWith(
        poll: currentPoll.copyWith(
          options: nextOptions,
          votesByVoter: currentVotes,
        ),
      );
    }).toList();

    emit(state.copyWith(posts: updated));
  }

  void toggleLike(String postId) {
    final updated = state.posts.map((post) {
      if (post.id != postId) return post;
      final nextLiked = !post.isLikedByMe;
      return post.copyWith(
        isLikedByMe: nextLiked,
        likes: post.likes + (nextLiked ? 1 : -1),
      );
    }).toList();

    emit(state.copyWith(posts: updated));
  }

  void addComment({
    required String postId,
    required String authorName,
    required String roleLabel,
    required String content,
  }) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final newComment = PostCommentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      authorName: authorName,
      roleLabel: roleLabel,
      content: trimmed,
      timeAgo: 'Just now',
    );

    final updated = state.posts.map((post) {
      if (post.id != postId) return post;
      return post.copyWith(
        comments: post.comments + 1,
        commentsList: [...post.commentsList, newComment],
      );
    }).toList();

    emit(state.copyWith(posts: updated));
  }

  void incrementShare(String postId) {
    final updated = state.posts.map((post) {
      if (post.id != postId) return post;
      return post.copyWith(shares: post.shares + 1);
    }).toList();

    emit(state.copyWith(posts: updated));
  }

  void toggleAcknowledge(String postId) {
    final updated = state.posts.map((post) {
      if (post.id != postId) return post;
      final nextAck = !post.isAcknowledgedByMe;
      return post.copyWith(
        isAcknowledgedByMe: nextAck,
        acknowledgedCount: post.acknowledgedCount + (nextAck ? 1 : -1),
      );
    }).toList();

    emit(state.copyWith(posts: updated));
  }
}