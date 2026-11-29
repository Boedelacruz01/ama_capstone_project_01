import 'package:equatable/equatable.dart';

enum ChannelType { broadcast, classGroup, direct }

class ChatMessageModel extends Equatable {
  final String id;
  final String senderName;
  final String senderRole;
  final bool isVerifiedStaff;
  final String topic; // e.g., 'General', 'Meeting Links', 'Assignments'
  final String text;
  final String timestamp;
  final bool isMe;
  final String? attachmentLabel;

  const ChatMessageModel({
    required this.id,
    required this.senderName,
    required this.senderRole,
    this.isVerifiedStaff = false,
    this.topic = 'General',
    required this.text,
    required this.timestamp,
    this.isMe = false,
    this.attachmentLabel,
  });

  @override
  List<Object?> get props => [
        id,
        senderName,
        topic,
        text,
        timestamp,
        isMe,
        attachmentLabel,
      ];
}

class ChatChannelModel extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final ChannelType type;
  final int unreadCount;
  final List<String> topics;
  final List<ChatMessageModel> messages;

  const ChatChannelModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.unreadCount = 0,
    this.topics = const ['General'],
    required this.messages,
  });

  ChatChannelModel copyWith({
    int? unreadCount,
    List<ChatMessageModel>? messages,
  }) {
    return ChatChannelModel(
      id: id,
      title: title,
      subtitle: subtitle,
      type: type,
      unreadCount: unreadCount ?? this.unreadCount,
      topics: topics,
      messages: messages ?? this.messages,
    );
  }

  @override
  List<Object?> get props => [id, title, type, unreadCount, messages];
}