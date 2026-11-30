import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/app_user_model.dart';
import '../data/feed_repository.dart';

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

  const PostPollOption({required this.id, required this.label, this.votes = 0});

  PostPollOption copyWith({String? label, int? votes}) {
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

  int get totalVotes => options.fold<int>(0, (total, opt) => total + opt.votes);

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
  final bool isLoading;
  final String? errorMessage;

  const FeedState({
    this.selectedFilter = 'All Campus',
    required this.posts,
    this.isLoading = false,
    this.errorMessage,
  });

  FeedState copyWith({
    String? selectedFilter,
    List<CampusPostModel>? posts,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FeedState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [selectedFilter, posts, isLoading, errorMessage];
}

class FeedCubit extends Cubit<FeedState> {
  FeedCubit({FeedRepository? repository})
    : _repository = repository ?? FeedRepository(),
      super(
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

  final FeedRepository _repository;
  StreamSubscription<List<Map<String, dynamic>>>? _subscription;

  void connectToFirestore() {
    disconnectFromFirestore();
    emit(state.copyWith(isLoading: true, clearError: true));
    _subscription = _repository.watchPosts().listen(
      (records) => emit(
        state.copyWith(
          posts: records.map(_postFromRecord).toList(growable: false),
          isLoading: false,
        ),
      ),
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(isLoading: false, errorMessage: error.toString()),
          );
        }
      },
    );
  }

  void disconnectFromFirestore() {
    _subscription?.cancel();
    _subscription = null;
    if (!isClosed) {
      emit(state.copyWith(posts: const [], isLoading: false, clearError: true));
    }
  }

  CampusPostModel _postFromRecord(Map<String, dynamic> data) {
    final isStaff =
        data['authorRole'] == 'faculty' || data['authorRole'] == 'registrar';
    final roleColor = isStaff ? AppColors.amaMaroon : const Color(0xFF1976D2);
    final createdAt = data['createdAt'];
    final created = createdAt is Timestamp
        ? createdAt.toDate()
        : DateTime.now();
    final age = DateTime.now().difference(created);
    final timeAgo = age.inMinutes < 60
        ? '${age.inMinutes}m ago'
        : age.inHours < 24
        ? '${age.inHours}h ago'
        : '${age.inDays}d ago';
    final commentRecords = data['commentsList'] as List? ?? const [];
    final comments = commentRecords
        .map((record) {
          final item = Map<String, dynamic>.from(record as Map);
          final timestamp = item['createdAt'];
          final date = timestamp is Timestamp
              ? timestamp.toDate()
              : DateTime.now();
          return PostCommentModel(
            id: item['id'] as String,
            authorName: item['authorName'] as String? ?? 'Campus member',
            roleLabel: item['authorRole'] as String? ?? 'Student',
            content: item['content'] as String? ?? '',
            timeAgo: '${DateTime.now().difference(date).inMinutes}m ago',
          );
        })
        .toList(growable: false);

    PostPollModel? poll;
    final pollData = data['poll'];
    if (pollData is Map) {
      final map = Map<String, dynamic>.from(pollData);
      final optionRecords = map['options'] as List? ?? const [];
      final options = optionRecords
          .map((record) {
            final option = Map<String, dynamic>.from(record as Map);
            final id = option['id'] as String;
            final voterRecords = data['pollVotesByUser'] as Map? ?? const {};
            final voteCount = voterRecords.values
                .where((value) => value == id)
                .length;
            return PostPollOption(
              id: id,
              label: option['label'] as String,
              votes: voteCount,
            );
          })
          .toList(growable: false);
      final voterRecords = data['pollVotesByUser'] as Map? ?? const {};
      final votesByVoter = <String, int>{};
      for (final entry in voterRecords.entries) {
        final index = options.indexWhere((option) => option.id == entry.value);
        if (index >= 0) votesByVoter[entry.key as String] = index;
      }
      poll = PostPollModel(
        question: map['question'] as String? ?? '',
        options: options,
        votesByVoter: votesByVoter,
      );
    }

    final author = data['authorName'] as String? ?? 'Campus member';
    return CampusPostModel(
      id: data['id'] as String,
      avatarLetter: author.isEmpty ? 'A' : author[0].toUpperCase(),
      avatarBgColor: roleColor,
      author: author,
      roleText: data['roleText'] as String? ?? '',
      roleColor: roleColor,
      roleIcon: isStaff ? Icons.verified : Icons.school,
      departmentTag: data['departmentTag'] as String? ?? 'All Campus',
      timeAgo: timeAgo,
      content: data['content'] as String? ?? '',
      isOfficialAdvisory: data['isOfficialAdvisory'] as bool? ?? false,
      likes: data['likesCount'] as int? ?? 0,
      isLikedByMe: data['isLikedByMe'] as bool? ?? false,
      comments: comments.length,
      commentsList: comments,
      shares: data['sharesCount'] as int? ?? 0,
      acknowledgedCount: data['acknowledgedCount'] as int? ?? 0,
      isAcknowledgedByMe: data['isAcknowledgedByMe'] as bool? ?? false,
      attachedPhotoTitle: data['attachedPhotoTitle'] as String?,
      attachedPdfName: data['attachedPdfName'] as String?,
      attachedPdfSize: data['attachedPdfSize'] as String?,
      poll: poll,
    );
  }

  void selectFilter(String filter) {
    emit(state.copyWith(selectedFilter: filter));
  }

  Future<void> createPost({
    required AppUserModel user,
    required String content,
    required bool isOfficialAdvisory,
    String? attachedPhotoTitle,
    String? attachedPdfName,
    String? attachedPdfSize,
    PostPollModel? poll,
  }) async {
    final trimmed = content.trim();
    final hasAttachment =
        attachedPhotoTitle != null || attachedPdfName != null || poll != null;

    if (trimmed.isEmpty && !hasAttachment) return;
    await _runAction(
      () => _repository.createPost(
        user: user,
        content: trimmed.isNotEmpty
            ? trimmed
            : (poll != null ? 'Campus Poll:' : 'Shared an attachment'),
        isOfficialAdvisory: isOfficialAdvisory,
        departmentTag: user.department == 'BSIT' ? 'BSIT Dept' : 'All Campus',
        attachedPhotoTitle: attachedPhotoTitle,
        attachedPdfName: attachedPdfName,
        attachedPdfSize: attachedPdfSize,
        poll: poll == null
            ? null
            : {
                'question': poll.question,
                'options': poll.options
                    .map((option) => {'id': option.id, 'label': option.label})
                    .toList(),
              },
      ),
    );
  }

  Future<void> voteOnPoll(
    String postId,
    int optionIndex, {
    String voterId = 'student',
  }) async {
    CampusPostModel? post;
    for (final item in state.posts) {
      if (item.id == postId) {
        post = item;
        break;
      }
    }
    final poll = post?.poll;
    if (poll == null || optionIndex < 0 || optionIndex >= poll.options.length) {
      return;
    }
    await _runAction(
      () => _repository.voteOnPoll(postId, poll.options[optionIndex].id),
    );
  }

  Future<void> toggleLike(String postId) =>
      _runAction(() => _repository.toggleLike(postId));

  Future<void> deletePost(String postId) =>
      _runAction(() => _repository.deletePost(postId));

  void addComment({
    required String postId,
    required String authorName,
    required String roleLabel,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;
    await _runAction(
      () => _repository.addComment(
        postId: postId,
        authorName: authorName,
        roleLabel: roleLabel,
        content: trimmed,
      ),
    );
  }

  Future<void> incrementShare(String postId) =>
      _runAction(() => _repository.incrementShare(postId));

  Future<void> toggleAcknowledge(String postId) =>
      _runAction(() => _repository.toggleAcknowledgement(postId));

  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
      emit(state.copyWith(clearError: true));
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not save this feed update.',
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(errorMessage: error.message));
    }
  }

  @override
  Future<void> close() {
    disconnectFromFirestore();
    return super.close();
  }
}
