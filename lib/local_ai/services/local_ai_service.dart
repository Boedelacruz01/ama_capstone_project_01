import 'dart:convert';

import 'package:ama_capstone_project_01/core/firebase/firebase_ai_service.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

class AiChatTurn {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String> suggestions;

  const AiChatTurn({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.suggestions = const [],
  });
}

class AiCourseInfo {
  final String subjectCode;
  final String subjectTitle;
  final String section;
  final String dayOfWeek;
  final String timeSlot;
  final String roomOrLink;
  final bool isOnCampus;
  final String professorName;
  final String consultationHours;
  final String joinCode;
  final List<String> enrolledUsns;

  const AiCourseInfo({
    required this.subjectCode,
    required this.subjectTitle,
    required this.section,
    required this.dayOfWeek,
    required this.timeSlot,
    required this.roomOrLink,
    required this.isOnCampus,
    required this.professorName,
    required this.consultationHours,
    required this.joinCode,
    required this.enrolledUsns,
  });
}

class AiPostInfo {
  final String author;
  final String departmentTag;
  final String content;
  final bool isOfficialAdvisory;
  final bool isAcknowledgedByMe;
  final int acknowledgedCount;
  final int totalStudents;
  final String? pollQuestion;
  final int pollTotalVotes;

  const AiPostInfo({
    required this.author,
    required this.departmentTag,
    required this.content,
    required this.isOfficialAdvisory,
    required this.isAcknowledgedByMe,
    required this.acknowledgedCount,
    required this.totalStudents,
    this.pollQuestion,
    this.pollTotalVotes = 0,
  });
}

class AiChannelInfo {
  final String id;
  final String title;
  final String subtitle;
  final int unreadCount;
  final List<String> recentMessages;

  const AiChannelInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.unreadCount,
    required this.recentMessages,
  });
}

class AiRequestInfo {
  final String referenceCode;
  final String studentName;
  final String studentUsn;
  final String program;
  final String documentType;
  final String statusLabel;

  const AiRequestInfo({
    required this.referenceCode,
    required this.studentName,
    required this.studentUsn,
    required this.program,
    required this.documentType,
    required this.statusLabel,
  });
}

class AiProgramPopulationInfo {
  final String programCode;
  final String programName;
  final int totalEnrolled;

  const AiProgramPopulationInfo({
    required this.programCode,
    required this.programName,
    required this.totalEnrolled,
  });
}

class AiCampusContext {
  final String userName;
  final String userRole; // 'student', 'faculty', or 'registrar'
  final String userIdOrUsn;
  final String department;
  final List<AiCourseInfo> courses;
  final List<AiPostInfo> posts;
  final List<AiChannelInfo> channels;
  final List<AiRequestInfo> requests;
  final List<AiProgramPopulationInfo> populations;
  final int totalCampusStudents;
  final AiChannelInfo? activeChannel;

  const AiCampusContext({
    required this.userName,
    required this.userRole,
    required this.userIdOrUsn,
    required this.department,
    this.courses = const [],
    this.posts = const [],
    this.channels = const [],
    this.requests = const [],
    this.populations = const [],
    this.totalCampusStudents = 0,
    this.activeChannel,
  });
}

class AiConversationMemory {
  final String? lastTopic;
  final String? lastCourseCode;
  final String? lastDay;
  final String? lastDocumentType;

  const AiConversationMemory({
    this.lastTopic,
    this.lastCourseCode,
    this.lastDay,
    this.lastDocumentType,
  });

  AiConversationMemory copyWith({
    String? lastTopic,
    String? lastCourseCode,
    String? lastDay,
    String? lastDocumentType,
  }) {
    return AiConversationMemory(
      lastTopic: lastTopic ?? this.lastTopic,
      lastCourseCode: lastCourseCode ?? this.lastCourseCode,
      lastDay: lastDay ?? this.lastDay,
      lastDocumentType: lastDocumentType ?? this.lastDocumentType,
    );
  }
}

class AiReplyResult {
  final String reply;
  final List<String> suggestions;
  final AiConversationMemory updatedMemory;
  final String engineUsed;

  const AiReplyResult({
    required this.reply,
    required this.suggestions,
    required this.updatedMemory,
    this.engineUsed = 'Local • AMAUAi',
  });
}

class LocalAiService {
  static const String assistantName = 'AMAUAi';

  LocalAiService({FirebaseAiService? firebaseAiService})
    : _firebaseAiService = firebaseAiService ?? FirebaseAiService();

  final FirebaseAiService _firebaseAiService;

  static List<String> defaultPromptsForRole(String role) {
    switch (role) {
      case 'faculty':
        return const [
          'Give my faculty briefing',
          'Check my class rosters',
          'Draft a class advisory',
          'Show unacknowledged posts',
        ];
      case 'registrar':
        return const [
          'Registrar queue summary',
          'Campus USN headcount',
          'Draft clearance reminder',
          'Document requirements',
        ];
      default:
        return const [
          'My daily campus briefing',
          'What is my schedule today?',
          'Any unread advisories?',
          'Check my Registrar docs',
        ];
    }
  }

  /// Generates a fast, deterministic reply from live [AiCampusContext] and
  /// [AiConversationMemory].
  AiReplyResult generateReply({
    required String prompt,
    required AiCampusContext context,
    AiConversationMemory memory = const AiConversationMemory(),
  }) {
    final clean = prompt.trim();
    final firstName = _firstNameOf(context.userName);

    if (clean.isEmpty) {
      return AiReplyResult(
        reply:
            'Hi $firstName! I\'m $assistantName. Ask me about your classes, faculty consultation hours, feed advisories, unread chats, Registrar requests, or drafting announcements.',
        suggestions: defaultPromptsForRole(context.userRole),
        updatedMemory: memory,
      );
    }

    final normalized = _normalizeText(clean);
    final tokens = normalized.split(' ').where((t) => t.isNotEmpty).toSet();

    // Continuation phrases ("tell me more", "what else", "details")
    if (_isContinuation(normalized, tokens) && memory.lastTopic != null) {
      final replayPrompt =
          memory.lastCourseCode != null &&
              (memory.lastTopic == 'schedule' ||
                  memory.lastTopic == 'professor' ||
                  memory.lastTopic == 'roster')
          ? '${memory.lastTopic} ${memory.lastCourseCode}'
          : memory.lastTopic!;
      return generateReply(
        prompt: replayPrompt,
        context: context,
        memory: memory,
      );
    }

    final matchedCourse = _findMatchingCourse(
      normalized,
      tokens,
      context.courses,
    );
    final resolvedCourse =
        matchedCourse ??
        (memory.lastCourseCode != null
            ? _findCourseByCode(memory.lastCourseCode!, context.courses)
            : null);

    final matchedDay = _extractDay(normalized, tokens);
    final hasDayShift =
        matchedDay == null &&
        memory.lastDay != null &&
        _matchesAny(normalized, tokens, [
          'what about',
          'how about',
          'same day',
          'that day',
          'other day',
        ]);
    final resolvedDay = matchedDay ?? (hasDayShift ? memory.lastDay : null);

    final matchedDocType = _extractDocumentType(normalized);
    final resolvedDocType = matchedDocType ?? memory.lastDocumentType;

    final scores = <String, int>{
      'identity': _scoreIdentity(normalized, tokens),
      'greeting': _scoreGreeting(normalized, tokens),
      'thanks': _scoreThanks(normalized, tokens),
      'briefing': _scoreBriefing(normalized, tokens),
      'draft': _scoreDraft(normalized, tokens),
      'professor': _scoreProfessor(normalized, tokens, resolvedCourse),
      'roster': _scoreRoster(normalized, tokens, resolvedCourse),
      'schedule': _scoreSchedule(
        normalized,
        tokens,
        matchedCourse: matchedCourse,
        resolvedCourse: resolvedCourse,
        resolvedDay: resolvedDay,
      ),
      'feed': _scoreFeed(normalized, tokens),
      'chats': _scoreChats(normalized, tokens, context.activeChannel != null),
      'registrar': _scoreRegistrar(normalized, tokens, matchedDocType != null),
      'campus': _scoreCampus(normalized, tokens),
    };

    var bestIntent = 'fallback';
    var bestScore = 0;
    for (final entry in scores.entries) {
      if (entry.value > bestScore) {
        bestScore = entry.value;
        bestIntent = entry.key;
      }
    }

    if (bestScore == 0) {
      return AiReplyResult(
        reply:
            'I\'m $assistantName, $firstName! Here is what I can check right now:\n'
            '• "My daily campus briefing"\n'
            '• "What is my schedule today?" or "Who is the prof for IT3201?"\n'
            '• "Any unread advisories or messages?"\n'
            '• "Check my Registrar document status"',
        suggestions: defaultPromptsForRole(context.userRole),
        updatedMemory: memory,
        engineUsed: 'Local • Fallback',
      );
    }

    switch (bestIntent) {
      case 'identity':
        final isCapabilityQuestion = _matchesAny(normalized, tokens, [
          'are you smart',
          'you are smart',
          'are you intelligent',
          'you are intelligent',
          'how smart',
          'what can you do',
          'what can you help with',
        ]);
        return AiReplyResult(
          reply: isCapabilityQuestion
              ? 'I can reason over the campus information available to me and help explain, draft, or summarize. I can make mistakes, especially when information is missing. Want to test me with a campus question?'
              : 'I\'m $assistantName, your campus AI assistant in AMAU Connect. I can help you check schedules, consultation hours, feed advisories, unread chats, and Registrar requests.',
          suggestions: defaultPromptsForRole(context.userRole),
          updatedMemory: memory.copyWith(lastTopic: 'identity'),
        );

      case 'greeting':
        final scopeLabel = switch (context.userRole) {
          'faculty' => 'Faculty workspace & class rosters',
          'registrar' => 'Registrar queue & campus headcount',
          _ => '${context.department} classes, advisories & Registrar status',
        };
        return AiReplyResult(
          reply:
              'Hello $firstName! I\'m $assistantName, ready to help with your $scopeLabel. What would you like to check?',
          suggestions: defaultPromptsForRole(context.userRole),
          updatedMemory: memory.copyWith(lastTopic: 'greeting'),
        );

      case 'thanks':
        return AiReplyResult(
          reply:
              'You\'re welcome, $firstName! Let me know anytime you need a campus update, schedule check, or message draft.',
          suggestions: defaultPromptsForRole(context.userRole),
          updatedMemory: memory,
        );

      case 'briefing':
        return _buildDailyBriefing(context, memory);

      case 'draft':
        return _buildSmartDraft(
          normalized,
          tokens,
          context,
          resolvedCourse,
          memory,
        );

      case 'professor':
        return _buildProfessorReply(context, resolvedCourse, memory);

      case 'roster':
        if (_matchesAny(normalized, tokens, [
          'population',
          'headcount',
          'campus total',
          'overall',
          'programs',
        ])) {
          return _buildPopulationReply(context, memory);
        }
        return _buildRosterReply(context, resolvedCourse, memory);

      case 'schedule':
        return _buildScheduleReply(
          context,
          matchedCourse: matchedCourse,
          resolvedCourse: resolvedCourse,
          resolvedDay: resolvedDay,
          memory: memory,
        );

      case 'feed':
        return _buildFeedReply(context, resolvedCourse, memory);

      case 'chats':
        return _buildChatsReply(context, memory);

      case 'registrar':
        return _buildRegistrarReply(
          normalized,
          tokens,
          context,
          resolvedDocType,
          memory,
        );

      case 'campus':
        return AiReplyResult(
          reply:
              'AMA Computer College Cavite (Ara Vista Campus, Gen. Trias):\n'
              '• Office of the Registrar: Window 1 & 2 • Mon–Sat, 8:00 AM – 5:00 PM\n'
              '• Dean\'s Office (CCS): 2nd Floor Faculty Room • Mon–Fri, 8:00 AM – 5:00 PM\n'
              '• Guidance & Counseling: Ground Floor Student Services • Mon–Fri, 8:00 AM – 5:00 PM',
          suggestions: ['Document requirements', 'My daily campus briefing'],
          updatedMemory: memory.copyWith(lastTopic: 'campus'),
        );

      default:
        return AiReplyResult(
          reply:
              'I\'m $assistantName, $firstName! Ask me for your daily briefing, a subject schedule, consultation hours, or Registrar status.',
          suggestions: defaultPromptsForRole(context.userRole),
          updatedMemory: memory,
          engineUsed: 'Local • Fallback',
        );
    }
  }

  /// Uses Firebase AI for generation and labels the deterministic fallback
  /// when the cloud request cannot be completed.
  Future<AiReplyResult> generateHybridReply({
    required String prompt,
    required AiCampusContext context,
    AiConversationMemory memory = const AiConversationMemory(),
    List<AiChatTurn> recentConversation = const [],
  }) async {
    final localResult = generateReply(
      prompt: prompt,
      context: context,
      memory: memory,
    );

    try {
      final reply = await _firebaseAiService.answerCampusQuestion(
        question: prompt.trim(),
        campusContext: buildFirebaseContextJson(context, memory: memory),
        conversationHistoryJson: jsonEncode(
          recentConversation.reversed
              .take(6)
              .toList()
              .reversed
              .map(
                (turn) => {
                  'role': turn.isUser ? 'user' : 'assistant',
                  'text': _truncateCampusContextField(turn.text, 500),
                },
              )
              .toList(),
        ),
      );
      return AiReplyResult(
        reply: reply,
        suggestions: localResult.suggestions,
        updatedMemory: localResult.updatedMemory,
        engineUsed: 'Firebase AI',
      );
    } on FirebaseAIException catch (error) {
      return _localFallback(localResult, error.message);
    } on FirebaseException catch (error) {
      return _localFallback(localResult, error.message ?? error.code);
    } on StateError catch (error) {
      return _localFallback(localResult, error.message);
    }
  }

  static String buildFirebaseContextJson(
    AiCampusContext context, {
    AiConversationMemory memory = const AiConversationMemory(),
  }) {
    final requestCounts = <String, int>{};
    for (final request in context.requests) {
      final key = '${request.documentType} — ${request.statusLabel}';
      requestCounts.update(key, (count) => count + 1, ifAbsent: () => 1);
    }

    final isRegistrar = context.userRole == 'registrar';
    return jsonEncode({
      'date': DateTime.now().toIso8601String().split('T').first,
      'role': context.userRole,
      'department': context.department,
      'conversationMemory': {
        'lastTopic': memory.lastTopic,
        'lastCourseCode': memory.lastCourseCode,
        'lastDay': memory.lastDay,
        'lastDocumentType': memory.lastDocumentType,
      },
      'courses': context.courses
          .take(20)
          .map(
            (course) => {
              'subjectCode': course.subjectCode,
              'subjectTitle': course.subjectTitle,
              'section': course.section,
              'day': course.dayOfWeek,
              'time': course.timeSlot,
              'location': course.isOnCampus ? course.roomOrLink : 'Online',
              'professor': course.professorName,
              'consultationHours': course.consultationHours,
              'enrolledCount': course.enrolledUsns.length,
            },
          )
          .toList(),
      'feedPosts': context.posts
          .take(10)
          .map(
            (post) => {
              'department': post.departmentTag,
              'isOfficialAdvisory': post.isOfficialAdvisory,
              'content': _truncateCampusContextField(post.content, 1000),
              'acknowledgedByCurrentUser': post.isAcknowledgedByMe,
              'pollQuestion': post.pollQuestion == null
                  ? null
                  : _truncateCampusContextField(post.pollQuestion!, 300),
              'pollVoteCount': post.pollTotalVotes,
            },
          )
          .toList(),
      'channels': context.channels
          .take(20)
          .map(
            (channel) => {
              'title': channel.title,
              'unreadCount': channel.unreadCount,
            },
          )
          .toList(),
      'activeChannel': context.activeChannel?.title,
      'registrarRequestCounts': requestCounts,
      'programPopulations': isRegistrar
          ? context.populations
                .take(20)
                .map(
                  (population) => {
                    'programCode': population.programCode,
                    'programName': population.programName,
                    'totalEnrolled': population.totalEnrolled,
                  },
                )
                .toList()
          : const [],
      'totalCampusStudents': isRegistrar ? context.totalCampusStudents : null,
    });
  }

  AiReplyResult _localFallback(AiReplyResult localResult, String error) {
    final detail = error.trim();
    return AiReplyResult(
      reply:
          'Firebase AI is unavailable${detail.isEmpty ? '' : ' ($detail)'}. '
          'Here is a local campus-data response instead:\n\n${localResult.reply}',
      suggestions: localResult.suggestions,
      updatedMemory: localResult.updatedMemory,
      engineUsed: localResult.engineUsed,
    );
  }

  static String _truncateCampusContextField(String value, int maxLength) {
    if (value.length <= maxLength) return value;
    return '${value.substring(0, maxLength)}…';
  }

  int _scoreIdentity(String text, Set<String> tokens) {
    var score = 0;
    if (text.contains('your name') ||
        text.contains('who are you') ||
        text.contains('what are you') ||
        text.contains('are you smart') ||
        text.contains('you are smart') ||
        text.contains('are you intelligent') ||
        text.contains('you are intelligent') ||
        text.contains('how smart') ||
        text.contains('what can you do') ||
        text.contains('what can you help with') ||
        text.contains('name mo') ||
        text.contains('pangalan mo')) {
      score += 6;
    }
    if (tokens.contains('name') &&
        (tokens.contains('your') ||
            tokens.contains('ai') ||
            tokens.contains('bot'))) {
      score += 4;
    }
    return score;
  }

  int _scoreGreeting(String text, Set<String> tokens) {
    if (tokens.length <= 3 &&
        _matchesAny(text, tokens, [
          'hi',
          'hello',
          'hey',
          'yo',
          'good morning',
          'good afternoon',
          'good evening',
          'kumusta',
          'kamusta',
        ])) {
      return 5;
    }
    return 0;
  }

  int _scoreThanks(String text, Set<String> tokens) {
    if (tokens.length <= 4 &&
        _matchesAny(text, tokens, [
          'thank you',
          'thanks',
          'thx',
          'ty',
          'salamat',
        ])) {
      return 5;
    }
    return 0;
  }

  int _scoreBriefing(String text, Set<String> tokens) {
    var score = 0;
    const phrases = [
      'daily campus briefing',
      'faculty briefing',
      'my briefing',
      'daily briefing',
      'catch me up',
      'what do i need',
      'todo today',
      'to do today',
    ];
    for (final p in phrases) {
      if (text.contains(p)) score += 6;
    }
    if (_matchesAny(text, tokens, [
      'briefing',
      'overview',
      'everything',
      'all updates',
      'dashboard',
    ])) {
      score += 4;
    }
    return score;
  }

  int _scoreDraft(String text, Set<String> tokens) {
    var score = 0;
    if (_matchesAny(text, tokens, [
      'draft',
      'write a',
      'compose',
      'template',
      'make an announcement',
      'excuse',
    ])) {
      score += 6;
    }
    if (tokens.contains('draft') || tokens.contains('compose')) {
      score += 4;
    }
    return score;
  }

  int _scoreProfessor(
    String text,
    Set<String> tokens,
    AiCourseInfo? resolvedCourse,
  ) {
    var score = 0;
    if (_matchesAny(text, tokens, [
      'prof',
      'professor',
      'instructor',
      'teacher',
      'faculty',
      'consult',
      'consultation',
      'office hours',
    ])) {
      score += 6;
    }
    if (score > 0 && resolvedCourse != null) {
      score += 2;
    }
    return score;
  }

  int _scoreRoster(
    String text,
    Set<String> tokens,
    AiCourseInfo? resolvedCourse,
  ) {
    var score = 0;
    if (_matchesAny(text, tokens, [
      'roster',
      'enrolled',
      'usn',
      'join code',
      'headcount',
      'population',
      'how many students',
    ])) {
      score += 6;
    }
    if (score > 0 && resolvedCourse != null) {
      score += 2;
    }
    return score;
  }

  int _scoreSchedule(
    String text,
    Set<String> tokens, {
    required AiCourseInfo? matchedCourse,
    required AiCourseInfo? resolvedCourse,
    required String? resolvedDay,
  }) {
    var score = 0;
    if (matchedCourse != null) {
      score += 5;
    }
    if (_matchesAny(text, tokens, [
      'schedule',
      'class',
      'classes',
      'when',
      'where',
      'room',
      'lab',
      'virtual',
      'link',
      'today',
      'tomorrow',
      'mon',
      'tue',
      'wed',
      'thu',
      'fri',
      'sat',
    ])) {
      score += 4;
    }
    if (resolvedDay != null && score > 0) {
      score += 2;
    }
    if (score > 0 && resolvedCourse != null) {
      score += 1;
    }
    return score;
  }

  int _scoreFeed(String text, Set<String> tokens) {
    if (_matchesAny(text, tokens, [
      'advisory',
      'advisories',
      'announcement',
      'feed',
      'post',
      'acknowledge',
      'poll',
      'news',
    ])) {
      return 6;
    }
    return 0;
  }

  int _scoreChats(String text, Set<String> tokens, bool hasActiveChannel) {
    if (_matchesAny(text, tokens, [
      'chat',
      'chats',
      'message',
      'messages',
      'unread',
      'summarize',
      'summary',
      'recap',
    ])) {
      return 6;
    }
    if (hasActiveChannel && tokens.contains('thread')) {
      return 4;
    }
    return 0;
  }

  int _scoreRegistrar(String text, Set<String> tokens, bool hasDocType) {
    var score = 0;
    if (_matchesAny(text, tokens, [
      'registrar',
      'document',
      'docs',
      'tor',
      'transcript',
      'good moral',
      'clearance',
      'permit',
      'coe',
      'enrollment',
      'pickup',
      'claim',
      'window',
      'requirement',
    ])) {
      score += 6;
    }
    if (hasDocType) {
      score += 3;
    }
    return score;
  }

  int _scoreCampus(String text, Set<String> tokens) {
    if (_matchesAny(text, tokens, [
      'campus',
      'ara vista',
      'gen. trias',
      'office',
      'dean',
      'guidance',
      'ssc',
      'jpcs',
      'hours',
    ])) {
      return 4;
    }
    return 0;
  }

  AiReplyResult _buildProfessorReply(
    AiCampusContext context,
    AiCourseInfo? contextualCourse,
    AiConversationMemory memory,
  ) {
    if (contextualCourse != null) {
      return AiReplyResult(
        reply:
            '${contextualCourse.subjectCode} (${contextualCourse.subjectTitle}) is taught by ${contextualCourse.professorName}.\n'
            '• Consultation Hours: ${contextualCourse.consultationHours}\n'
            '• Section: ${contextualCourse.section}',
        suggestions: [
          'Schedule for ${contextualCourse.subjectCode}',
          'Enrolled USNs in ${contextualCourse.subjectCode}',
          'Draft consultation message',
        ],
        updatedMemory: memory.copyWith(
          lastTopic: 'professor',
          lastCourseCode: contextualCourse.subjectCode,
        ),
      );
    }

    if (context.courses.isEmpty) {
      return AiReplyResult(
        reply: 'No active courses are loaded in your schedule right now.',
        suggestions: defaultPromptsForRole(context.userRole),
        updatedMemory: memory.copyWith(lastTopic: 'professor'),
      );
    }

    final profLines = context.courses
        .map(
          (c) =>
              '• ${c.subjectCode} — ${c.professorName} (${c.consultationHours})',
        )
        .join('\n');
    return AiReplyResult(
      reply:
          'Here are your instructors and consultation schedules:\n$profLines',
      suggestions: ['What is my schedule today?', 'Draft consultation message'],
      updatedMemory: memory.copyWith(lastTopic: 'professor'),
    );
  }

  AiReplyResult _buildRosterReply(
    AiCampusContext context,
    AiCourseInfo? contextualCourse,
    AiConversationMemory memory,
  ) {
    if (contextualCourse != null) {
      final sampleUsns = contextualCourse.enrolledUsns.isEmpty
          ? 'No USNs enrolled yet'
          : contextualCourse.enrolledUsns.take(5).join(', ');
      return AiReplyResult(
        reply:
            '${contextualCourse.subjectCode} (${contextualCourse.section}) Roster:\n'
            '• Enrolled Count: ${contextualCourse.enrolledUsns.length} student(s)\n'
            '• Join Code: ${contextualCourse.joinCode}\n'
            '• USNs: $sampleUsns',
        suggestions: [
          'Schedule for ${contextualCourse.subjectCode}',
          'Consultation hours for ${contextualCourse.subjectCode}',
        ],
        updatedMemory: memory.copyWith(
          lastTopic: 'roster',
          lastCourseCode: contextualCourse.subjectCode,
        ),
      );
    }

    if (context.courses.isNotEmpty) {
      final summary = context.courses
          .map(
            (c) =>
                '• ${c.subjectCode} (${c.section}): ${c.enrolledUsns.length} USNs • Code: ${c.joinCode}',
          )
          .join('\n');
      return AiReplyResult(
        reply: 'Here is the enrollment summary across your classes:\n$summary',
        suggestions: ['Give my daily briefing', 'Draft a class advisory'],
        updatedMemory: memory.copyWith(lastTopic: 'roster'),
      );
    }

    return AiReplyResult(
      reply: 'No class rosters are available right now.',
      suggestions: defaultPromptsForRole(context.userRole),
      updatedMemory: memory.copyWith(lastTopic: 'roster'),
    );
  }

  AiReplyResult _buildScheduleReply(
    AiCampusContext context, {
    required AiCourseInfo? matchedCourse,
    required AiCourseInfo? resolvedCourse,
    required String? resolvedDay,
    required AiConversationMemory memory,
  }) {
    final firstName = _firstNameOf(context.userName);

    if (matchedCourse != null) {
      final mode = matchedCourse.isOnCampus ? 'On-Campus' : 'Virtual Mode';
      return AiReplyResult(
        reply:
            '${matchedCourse.subjectCode} • ${matchedCourse.subjectTitle} (${matchedCourse.section})\n'
            '• Schedule: ${matchedCourse.dayOfWeek}, ${matchedCourse.timeSlot}\n'
            '• Location / Link: ${matchedCourse.roomOrLink} ($mode)\n'
            '• Instructor: ${matchedCourse.professorName}',
        suggestions: [
          'Who is the prof for ${matchedCourse.subjectCode}?',
          'Check ${matchedCourse.subjectCode} roster',
          'What is my schedule tomorrow?',
        ],
        updatedMemory: memory.copyWith(
          lastTopic: 'schedule',
          lastCourseCode: matchedCourse.subjectCode,
          lastDay: matchedCourse.dayOfWeek,
        ),
      );
    }

    if (resolvedDay != null) {
      final dayCourses = context.courses
          .where((c) => c.dayOfWeek == resolvedDay)
          .toList();
      if (dayCourses.isEmpty) {
        return AiReplyResult(
          reply:
              'You have no scheduled classes on $resolvedDay, $firstName. Great time for independent study or Registrar errands!',
          suggestions: [
            'Show all my classes',
            'Any unread advisories?',
            'Check my Registrar docs',
          ],
          updatedMemory: memory.copyWith(
            lastTopic: 'schedule',
            lastDay: resolvedDay,
          ),
        );
      }

      final lines = dayCourses
          .map(
            (c) =>
                '• ${c.subjectCode} (${c.section}): ${c.timeSlot}\n  ${c.isOnCampus ? 'Room' : 'Link'}: ${c.roomOrLink}',
          )
          .join('\n');
      return AiReplyResult(
        reply: 'Your classes for $resolvedDay:\n$lines',
        suggestions: [
          'Who is the prof for ${dayCourses.first.subjectCode}?',
          'Show all my classes',
        ],
        updatedMemory: memory.copyWith(
          lastTopic: 'schedule',
          lastCourseCode: dayCourses.first.subjectCode,
          lastDay: resolvedDay,
        ),
      );
    }

    if (context.courses.isEmpty) {
      return AiReplyResult(
        reply: 'You currently have no classes listed in your schedule.',
        suggestions: defaultPromptsForRole(context.userRole),
        updatedMemory: memory.copyWith(lastTopic: 'schedule'),
      );
    }

    final allLines = context.courses
        .map(
          (c) =>
              '• ${c.dayOfWeek} • ${c.subjectCode}: ${c.timeSlot} (${c.roomOrLink})',
        )
        .join('\n');
    return AiReplyResult(
      reply: 'Here is your full class schedule:\n$allLines',
      suggestions: ['Who are my professors?', 'Any unread advisories?'],
      updatedMemory: memory.copyWith(
        lastTopic: 'schedule',
        lastCourseCode:
            resolvedCourse?.subjectCode ?? context.courses.first.subjectCode,
      ),
    );
  }

  AiReplyResult _buildFeedReply(
    AiCampusContext context,
    AiCourseInfo? course,
    AiConversationMemory memory,
  ) {
    final advisories = context.posts
        .where((p) => p.isOfficialAdvisory)
        .toList();
    final unack = advisories.where((p) => !p.isAcknowledgedByMe).toList();
    final polls = context.posts.where((p) => p.pollQuestion != null).toList();

    if (advisories.isEmpty && polls.isEmpty) {
      return AiReplyResult(
        reply:
            'There are no official advisories or active polls on the Campus Feed right now.',
        suggestions: defaultPromptsForRole(context.userRole),
        updatedMemory: memory.copyWith(lastTopic: 'feed'),
      );
    }

    final buffer = StringBuffer();
    if (context.userRole == 'student' && unack.isNotEmpty) {
      buffer.writeln(
        'You have ${unack.length} unacknowledged Official Advisory(ies):',
      );
      for (final p in unack.take(3)) {
        buffer.writeln('• ${p.author}: "${_truncate(p.content, 85)}"');
      }
    } else if (advisories.isNotEmpty) {
      buffer.writeln(
        'Latest Official Campus Advisories (${advisories.length}):',
      );
      for (final p in advisories.take(3)) {
        buffer.writeln(
          '• ${p.author} (${p.acknowledgedCount}/${p.totalStudents} ack): "${_truncate(p.content, 75)}"',
        );
      }
    }

    if (polls.isNotEmpty) {
      buffer.writeln('\nActive Campus Polls:');
      for (final pollPost in polls.take(2)) {
        buffer.writeln(
          '• "${pollPost.pollQuestion}" (${pollPost.pollTotalVotes} votes)',
        );
      }
    }

    return AiReplyResult(
      reply: buffer.toString().trim(),
      suggestions: [
        'My daily campus briefing',
        'Check unread chats',
        if (course != null) 'Schedule for ${course.subjectCode}',
      ],
      updatedMemory: memory.copyWith(lastTopic: 'feed'),
    );
  }

  AiReplyResult _buildChatsReply(
    AiCampusContext context,
    AiConversationMemory memory,
  ) {
    if (context.activeChannel != null) {
      final ch = context.activeChannel!;
      final msgs = ch.recentMessages.isEmpty
          ? 'No messages yet in this thread.'
          : ch.recentMessages.take(4).map((m) => '• $m').join('\n');
      return AiReplyResult(
        reply: 'Recap of ${ch.title} (${ch.subtitle}):\n$msgs',
        suggestions: ['My daily campus briefing', 'What is my schedule today?'],
        updatedMemory: memory.copyWith(lastTopic: 'chats'),
      );
    }

    final unreadChannels = context.channels
        .where((c) => c.unreadCount > 0)
        .toList();
    final totalUnread = unreadChannels.fold<int>(
      0,
      (sum, c) => sum + c.unreadCount,
    );

    if (unreadChannels.isEmpty) {
      return AiReplyResult(
        reply:
            'You\'re all caught up! You have 0 unread messages across ${context.channels.length} campus chat channels.',
        suggestions: ['Any unread advisories?', 'What is my schedule today?'],
        updatedMemory: memory.copyWith(lastTopic: 'chats'),
      );
    }

    final lines = unreadChannels
        .map((c) {
          final preview = c.recentMessages.isNotEmpty
              ? ' — "${_truncate(c.recentMessages.last, 60)}"'
              : '';
          return '• ${c.title} (${c.unreadCount} unread)$preview';
        })
        .join('\n');

    return AiReplyResult(
      reply:
          'You have $totalUnread unread message(s) across ${unreadChannels.length} channel(s):\n$lines',
      suggestions: ['My daily campus briefing', 'Check my Registrar docs'],
      updatedMemory: memory.copyWith(lastTopic: 'chats'),
    );
  }

  AiReplyResult _buildRegistrarReply(
    String text,
    Set<String> tokens,
    AiCampusContext context,
    String? docType,
    AiConversationMemory memory,
  ) {
    if (_matchesAny(text, tokens, [
      'requirement',
      'how to',
      'need for',
      'process',
    ])) {
      final focus = docType != null
          ? '\n• Focus on $docType: Submit via the Registrar tab and claim with your QR stub at Window 1 & 2.'
          : '';
      return AiReplyResult(
        reply:
            'AMA Cavite Registrar Document Guide (Window 1 & 2, Ara Vista Campus):\n'
            '• Certificate of Enrollment / Grades: Submit via Registrar tab; claim with QR stub.\n'
            '• Exam Permit: Requires verified trimester clearance.\n'
            '• Good Moral Certificate: Requires cleared Registrar status + Guidance endorsement.\n'
            '• Transcript of Records (TOR): Submit request in Registrar tab; processing takes 3–5 working days.$focus',
        suggestions: ['Check my Registrar docs', 'Registrar queue summary'],
        updatedMemory: memory.copyWith(
          lastTopic: 'registrar',
          lastDocumentType: docType,
        ),
      );
    }

    if (context.requests.isEmpty) {
      return AiReplyResult(
        reply:
            'There are currently no document requests in the queue. You can submit a new request anytime under the Registrar tab.',
        suggestions: ['Document requirements', 'Campus USN headcount'],
        updatedMemory: memory.copyWith(
          lastTopic: 'registrar',
          lastDocumentType: docType,
        ),
      );
    }

    final userRequests = context.userRole == 'student'
        ? context.requests
              .where((r) => r.studentUsn == context.userIdOrUsn)
              .toList()
        : context.requests;
    final listToShow = userRequests.isNotEmpty
        ? userRequests
        : context.requests;

    final lines = listToShow
        .take(4)
        .map(
          (r) =>
              '• ${r.referenceCode} — ${r.documentType} (${r.studentName}): ${r.statusLabel.toUpperCase()}',
        )
        .join('\n');

    return AiReplyResult(
      reply: 'Registrar Document Request Status:\n$lines',
      suggestions: ['Document requirements', 'Campus USN headcount'],
      updatedMemory: memory.copyWith(
        lastTopic: 'registrar',
        lastDocumentType: docType,
      ),
    );
  }

  AiReplyResult _buildDailyBriefing(
    AiCampusContext context,
    AiConversationMemory memory,
  ) {
    final firstName = _firstNameOf(context.userName);
    final todayShort = _dayAbbrev(DateTime.now().weekday);
    final todaysClasses = context.courses
        .where((c) => c.dayOfWeek == todayShort)
        .toList();
    final unreadChats = context.channels.fold<int>(
      0,
      (sum, c) => sum + c.unreadCount,
    );

    if (context.userRole == 'faculty') {
      final totalEnrolled = context.courses.fold<int>(
        0,
        (sum, c) => sum + c.enrolledUsns.length,
      );
      return AiReplyResult(
        reply:
            'Faculty Daily Briefing for $firstName:\n'
            '• Classes: ${context.courses.length} active subjects ($totalEnrolled total enrolled USNs)\n'
            '• Today ($todayShort): ${todaysClasses.isEmpty ? 'No scheduled lectures' : '${todaysClasses.length} class(es) scheduled'}\n'
            '• Messages: $unreadChats unread student/channel message(s)\n'
            '• Campus Feed: ${context.posts.where((p) => p.isOfficialAdvisory).length} active official advisories',
        suggestions: [
          'Check my class rosters',
          'Draft a class advisory',
          'Check unread chats',
        ],
        updatedMemory: memory.copyWith(
          lastTopic: 'briefing',
          lastDay: todayShort,
        ),
      );
    }

    if (context.userRole == 'registrar') {
      final pendingReqs = context.requests
          .where((r) => r.statusLabel.toLowerCase() != 'claimed')
          .length;
      final readyReqs = context.requests
          .where((r) => r.statusLabel.toLowerCase().contains('ready'))
          .length;
      return AiReplyResult(
        reply:
            'Registrar Daily Briefing for $firstName:\n'
            '• Verified Campus Population: ${context.totalCampusStudents} Active USNs\n'
            '• Document Queue: $pendingReqs active request(s) ($readyReqs ready for QR pickup)\n'
            '• Broadcasts & Chats: $unreadChats unread message(s)',
        suggestions: [
          'Registrar queue summary',
          'Campus USN headcount',
          'Draft clearance reminder',
        ],
        updatedMemory: memory.copyWith(
          lastTopic: 'briefing',
          lastDay: todayShort,
        ),
      );
    }

    final unackAdvisories = context.posts
        .where((p) => p.isOfficialAdvisory && !p.isAcknowledgedByMe)
        .length;
    final readyDocs = context.requests
        .where((r) => r.statusLabel.toLowerCase().contains('ready'))
        .length;

    final classSummary = todaysClasses.isEmpty
        ? 'No classes scheduled today ($todayShort)'
        : todaysClasses
              .map((c) => '${c.subjectCode} at ${c.timeSlot}')
              .join(', ');

    return AiReplyResult(
      reply:
          'Daily Campus Briefing for $firstName:\n'
          '• Today ($todayShort): $classSummary\n'
          '• Official Advisories: $unackAdvisories awaiting your receipt acknowledgment\n'
          '• Campus Chats: $unreadChats unread message(s)\n'
          '• Registrar: $readyDocs document(s) ready for QR pickup at Window 1 & 2',
      suggestions: [
        'Show all my classes',
        'Any unread advisories?',
        'Check my Registrar docs',
      ],
      updatedMemory: memory.copyWith(
        lastTopic: 'briefing',
        lastDay: todayShort,
      ),
    );
  }

  AiReplyResult _buildSmartDraft(
    String text,
    Set<String> tokens,
    AiCampusContext context,
    AiCourseInfo? course,
    AiConversationMemory memory,
  ) {
    if (context.userRole == 'registrar' || tokens.contains('clearance')) {
      return AiReplyResult(
        reply:
            'Here is a ready-to-post Registrar notice:\n\n'
            '"ADVISORY: Students requesting Midterm Exam Permits, Good Moral Certificates, or TOR are reminded to settle trimester clearance first. Claim approved documents at Admin Window 1 & 2 (Ara Vista Campus) with your QR stub."',
        suggestions: ['Registrar queue summary', 'Campus USN headcount'],
        updatedMemory: memory.copyWith(lastTopic: 'draft'),
      );
    }

    if (context.userRole == 'faculty' || tokens.contains('advisory')) {
      final target =
          course ?? (context.courses.isNotEmpty ? context.courses.first : null);
      final subjectLabel = target != null
          ? '${target.subjectCode} (${target.section})'
          : 'our class';
      return AiReplyResult(
        reply:
            'Here is a ready-to-post Official Advisory:\n\n'
            '"CLASS ADVISORY ($subjectLabel): Please check our class channel for updated lab instructions and submission guidelines. Kindly click \'Acknowledge Receipt\' below once read."',
        suggestions: ['Check my class rosters', 'Give my faculty briefing'],
        updatedMemory: memory.copyWith(
          lastTopic: 'draft',
          lastCourseCode: target?.subjectCode,
        ),
      );
    }

    final target =
        course ?? (context.courses.isNotEmpty ? context.courses.first : null);
    final prof = target?.professorName ?? 'Professor';
    final subj = target?.subjectCode ?? 'Subject';
    return AiReplyResult(
      reply:
          'Here is a polite consultation message you can send:\n\n'
          '"Good day $prof! I am ${context.userName} (${context.department}, USN ${context.userIdOrUsn}) from your $subj class. May I request a brief consultation during your office hours regarding our current activity? Thank you!"',
      suggestions: ['Who are my professors?', 'My daily campus briefing'],
      updatedMemory: memory.copyWith(
        lastTopic: 'draft',
        lastCourseCode: target?.subjectCode,
      ),
    );
  }

  AiReplyResult _buildPopulationReply(
    AiCampusContext context,
    AiConversationMemory memory,
  ) {
    if (context.populations.isEmpty) {
      return AiReplyResult(
        reply:
            'Total verified campus population is ${context.totalCampusStudents} Active USNs at Ara Vista Campus, Gen. Trias.',
        suggestions: defaultPromptsForRole(context.userRole),
        updatedMemory: memory.copyWith(lastTopic: 'population'),
      );
    }

    final breakdown = context.populations
        .map(
          (p) =>
              '• ${p.programCode} (${p.programName}): ${p.totalEnrolled} USNs',
        )
        .join('\n');

    return AiReplyResult(
      reply:
          'AMA Cavite Verified Population (${context.totalCampusStudents} Total Active USNs):\n$breakdown',
      suggestions: ['Registrar queue summary', 'My daily campus briefing'],
      updatedMemory: memory.copyWith(lastTopic: 'population'),
    );
  }

  AiCourseInfo? _findMatchingCourse(
    String normalized,
    Set<String> tokens,
    List<AiCourseInfo> courses,
  ) {
    for (final c in courses) {
      final code = c.subjectCode.toLowerCase();
      if (normalized.contains(code)) return c;
    }
    for (final c in courses) {
      final titleTokens = c.subjectTitle
          .toLowerCase()
          .split(RegExp(r'[\s&/()-]+'))
          .where((w) => w.length >= 4);
      if (titleTokens.any((w) => tokens.contains(w))) return c;
    }
    return null;
  }

  AiCourseInfo? _findCourseByCode(String code, List<AiCourseInfo> courses) {
    for (final c in courses) {
      if (c.subjectCode.toLowerCase() == code.toLowerCase()) return c;
    }
    return null;
  }

  String? _extractDay(String normalized, Set<String> tokens) {
    final now = DateTime.now();
    if (tokens.contains('today')) {
      return _dayAbbrev(now.weekday);
    }
    if (tokens.contains('tomorrow')) {
      return _dayAbbrev(now.add(const Duration(days: 1)).weekday);
    }

    const dayMap = {
      'mon': 'Mon',
      'monday': 'Mon',
      'tue': 'Tue',
      'tuesday': 'Tue',
      'wed': 'Wed',
      'wednesday': 'Wed',
      'thu': 'Thu',
      'thursday': 'Thu',
      'fri': 'Fri',
      'friday': 'Fri',
      'sat': 'Sat',
      'saturday': 'Sat',
    };
    for (final entry in dayMap.entries) {
      if (tokens.contains(entry.key) || normalized.contains(' ${entry.key} ')) {
        return entry.value;
      }
    }
    return null;
  }

  String? _extractDocumentType(String normalized) {
    if (normalized.contains('tor') || normalized.contains('transcript')) {
      return 'TOR';
    }
    if (normalized.contains('good moral')) {
      return 'Good Moral';
    }
    if (normalized.contains('permit')) {
      return 'Permit';
    }
    if (normalized.contains('coe') || normalized.contains('enrollment')) {
      return 'COE';
    }
    if (normalized.contains('grades')) {
      return 'Grades';
    }
    return null;
  }

  bool _isContinuation(String normalized, Set<String> tokens) {
    if (tokens.length > 5) return false;
    return _matchesAny(normalized, tokens, [
      'more details',
      'tell me more',
      'what else',
      'continue',
    ]);
  }

  String _dayAbbrev(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      default:
        return 'Sun';
    }
  }

  String _firstNameOf(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'there';
  }

  String _normalizeText(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r"['’]"), '')
        .replaceAll(RegExp(r'[^a-z0-9\s]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _matchesAny(String text, Set<String> tokens, List<String> keywords) {
    for (final k in keywords) {
      if (k.contains(' ')) {
        if (text.contains(k)) return true;
      } else {
        if (tokens.contains(k)) return true;
      }
    }
    return false;
  }

  String _truncate(String text, int maxLen) {
    final singleLine = text.replaceAll('\n', ' ').trim();
    if (singleLine.length <= maxLen) return singleLine;
    return '${singleLine.substring(0, maxLen).trim()}...';
  }
}
