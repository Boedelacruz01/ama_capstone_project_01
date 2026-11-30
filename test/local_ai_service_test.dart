import 'dart:convert';

import 'package:ama_capstone_project_01/core/firebase/firebase_ai_service.dart';
import 'package:ama_capstone_project_01/local_ai/services/local_ai_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFirebaseAiService implements FirebaseAiService {
  String? receivedConversationHistoryJson;

  @override
  Future<String> answerCampusQuestion({
    required String question,
    required String campusContext,
    required String conversationHistoryJson,
  }) async {
    receivedConversationHistoryJson = conversationHistoryJson;
    return 'Fake answer';
  }

  @override
  Future<String> summarizeMessages({
    required String channelTitle,
    required List<String> messages,
  }) async => 'Fake summary';
}

void main() {
  test('answers capability questions directly', () {
    final result = LocalAiService(firebaseAiService: _FakeFirebaseAiService())
        .generateReply(
          prompt: 'im asking if you are smart',
          context: const AiCampusContext(
            userName: 'Test Student',
            userRole: 'student',
            userIdOrUsn: '',
            department: 'BSIT',
          ),
        );

    expect(result.reply, contains('I can reason'));
    expect(result.reply, contains('I can make mistakes'));
    expect(result.reply, isNot(contains('My daily campus briefing')));
  });

  test('sends only the six most recent AMAU AI turns', () async {
    final firebaseAiService = _FakeFirebaseAiService();
    final service = LocalAiService(firebaseAiService: firebaseAiService);
    final context = const AiCampusContext(
      userName: 'Test Student',
      userRole: 'student',
      userIdOrUsn: '',
      department: 'BSIT',
    );
    final recentConversation = List.generate(
      8,
      (index) => AiChatTurn(
        text: 'turn $index',
        isUser: index.isEven,
        timestamp: DateTime(2026, 1, 1),
      ),
    );

    await service.generateHybridReply(
      prompt: 'continue',
      context: context,
      recentConversation: recentConversation,
    );

    final sentTurns =
        (jsonDecode(firebaseAiService.receivedConversationHistoryJson!)
                as List<dynamic>)
            .cast<Map<String, dynamic>>();
    expect(sentTurns.map((turn) => turn['text']), [
      'turn 2',
      'turn 3',
      'turn 4',
      'turn 5',
      'turn 6',
      'turn 7',
    ]);
  });

  test(
    'Firebase context omits student identifiers and private chat content',
    () {
      final context = AiCampusContext(
        userName: 'Private Student Name',
        userRole: 'student',
        userIdOrUsn: 'USN-PRIVATE',
        department: 'BSIT',
        courses: [
          AiCourseInfo(
            subjectCode: 'IT3201',
            subjectTitle: 'Systems Analysis',
            section: 'BSIT-3A',
            dayOfWeek: 'Monday',
            timeSlot: '9:00 AM',
            roomOrLink: 'https://private-meeting.example',
            isOnCampus: false,
            professorName: 'Professor Name',
            consultationHours: '2:00 PM',
            joinCode: 'PRIVATE-JOIN-CODE',
            enrolledUsns: const ['ENROLLED-USN'],
          ),
        ],
        channels: [
          AiChannelInfo(
            id: 'private-channel-id',
            title: 'BSIT Announcements',
            subtitle: 'Private subtitle',
            unreadCount: 2,
            recentMessages: const ['PRIVATE CHAT MESSAGE'],
          ),
        ],
        requests: const [
          AiRequestInfo(
            referenceCode: 'PRIVATE-REFERENCE',
            studentName: 'Private Request Name',
            studentUsn: 'REQUEST-USN',
            program: 'BSIT',
            documentType: 'Transcript',
            statusLabel: 'pending',
          ),
        ],
      );

      final json = LocalAiService.buildFirebaseContextJson(context);

      expect(json, contains('IT3201'));
      expect(json, contains('BSIT Announcements'));
      expect(json, contains('Transcript'));
      expect(json, isNot(contains('Private Student Name')));
      expect(json, isNot(contains('USN-PRIVATE')));
      expect(json, isNot(contains('ENROLLED-USN')));
      expect(json, isNot(contains('PRIVATE-JOIN-CODE')));
      expect(json, isNot(contains('private-meeting.example')));
      expect(json, isNot(contains('PRIVATE CHAT MESSAGE')));
      expect(json, isNot(contains('PRIVATE-REFERENCE')));
      expect(json, isNot(contains('Private Request Name')));
      expect(json, isNot(contains('REQUEST-USN')));
    },
  );
}
