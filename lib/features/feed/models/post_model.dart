class PostComment {
  final String id;
  final String authorName;
  final String roleLabel;
  final String content;
  final String timeAgo;

  const PostComment({
    required this.id,
    required this.authorName,
    required this.roleLabel,
    required this.content,
    required this.timeAgo,
  });
}

class PostModel {
  final String id;
  final String authorName;
  final String roleText;
  final String departmentTag;
  final String timeAgo;
  final String content;
  final bool isOfficialAdvisory;
  final int likesCount;
  final bool isLiked;
  final List<PostComment> comments;
  final int sharesCount;

  const PostModel({
    required this.id,
    required this.authorName,
    required this.roleText,
    required this.departmentTag,
    required this.timeAgo,
    required this.content,
    this.isOfficialAdvisory = false,
    this.likesCount = 0,
    this.isLiked = false,
    this.comments = const [],
    this.sharesCount = 0,
  });

  PostModel copyWith({
    int? likesCount,
    bool? isLiked,
    List<PostComment>? comments,
    int? sharesCount,
  }) {
    return PostModel(
      id: id,
      authorName: authorName,
      roleText: roleText,
      departmentTag: departmentTag,
      timeAgo: timeAgo,
      content: content,
      isOfficialAdvisory: isOfficialAdvisory,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      comments: comments ?? this.comments,
      sharesCount: sharesCount ?? this.sharesCount,
    );
  }
}