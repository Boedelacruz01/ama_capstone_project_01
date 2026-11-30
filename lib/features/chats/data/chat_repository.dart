import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';

import '../models/chat_models.dart';

class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<ChatChannelModel>> watchChannels() {
    return _firestore
        .collection('channels')
        .where('visibility', isEqualTo: 'campus')
        .snapshots()
        .switchMap((snapshot) {
          final channels = snapshot.docs
              .map((doc) => _channelFromMap(doc.id, doc.data()))
              .toList();
          if (channels.isEmpty) return Stream.value(const <ChatChannelModel>[]);

          final messageStreams = channels
              .map(
                (channel) => _firestore
                    .collection('channels')
                    .doc(channel.id)
                    .collection('messages')
                    .orderBy('createdAt', descending: false)
                    .snapshots()
                    .map(
                      (messages) => messages.docs
                          .map((doc) => _messageFromMap(doc.id, doc.data()))
                          .toList(),
                    ),
              )
              .toList();

          return CombineLatestStream.list(messageStreams).map(
            (messagesByChannel) => List<ChatChannelModel>.generate(
              channels.length,
              (index) =>
                  channels[index].copyWith(messages: messagesByChannel[index]),
            ),
          );
        });
  }

  Future<void> sendMessage({
    required String channelId,
    required String text,
    required String topic,
    String? attachmentLabel,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before sending a message.');
    final profile = await _firestore.collection('users').doc(user.uid).get();
    final data = profile.data();
    if (!profile.exists || data == null || data['isVerified'] != true) {
      throw StateError(
        'A verified Firebase profile is required to send messages.',
      );
    }
    final role = data['role'] as String? ?? 'student';
    await _firestore
        .collection('channels')
        .doc(channelId)
        .collection('messages')
        .add({
          'authorUid': user.uid,
          'senderName': data['fullName'] as String? ?? 'Campus member',
          'senderRole': data['sectionOrTitle'] as String? ?? role,
          'isVerifiedStaff': role != 'student',
          'topic': topic,
          'text': text.trim(),
          'attachmentLabel': attachmentLabel,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> createClassChannel({
    required String id,
    required String title,
    required String subtitle,
    required List<String> topics,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before creating a channel.');
    await _firestore.collection('channels').doc(id).set({
      'title': title,
      'subtitle': subtitle,
      'type': 'classGroup',
      'visibility': 'campus',
      'topics': topics,
      'memberIds': [user.uid],
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  ChatChannelModel _channelFromMap(String id, Map<String, dynamic> data) {
    final type = switch (data['type']) {
      'broadcast' => ChannelType.broadcast,
      'classGroup' => ChannelType.classGroup,
      'direct' => ChannelType.direct,
      final other => throw FormatException('Unknown chat channel type: $other'),
    };
    final topics = data['topics'];
    return ChatChannelModel(
      id: id,
      title: data['title'] as String,
      subtitle: data['subtitle'] as String? ?? '',
      type: type,
      topics: topics is List
          ? topics.map((value) => value as String).toList()
          : const ['General'],
      messages: const [],
    );
  }

  ChatMessageModel _messageFromMap(String id, Map<String, dynamic> data) {
    final timestamp = data['createdAt'];
    final date = timestamp is Timestamp ? timestamp.toDate() : DateTime.now();
    final now = DateTime.now();
    final label = now.difference(date).inDays == 0
        ? '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}'
        : now.difference(date).inDays == 1
        ? 'Yesterday'
        : '${date.month}/${date.day}';
    return ChatMessageModel(
      id: id,
      senderName: data['senderName'] as String? ?? 'Campus member',
      senderRole: data['senderRole'] as String? ?? 'Student',
      isVerifiedStaff: data['isVerifiedStaff'] as bool? ?? false,
      topic: data['topic'] as String? ?? 'General',
      text: data['text'] as String? ?? '',
      timestamp: label,
      isMe: data['authorUid'] == _auth.currentUser?.uid,
      attachmentLabel: data['attachmentLabel'] as String?,
    );
  }
}
