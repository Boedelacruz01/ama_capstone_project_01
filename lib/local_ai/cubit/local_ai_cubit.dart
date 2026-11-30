import 'package:ama_capstone_project_01/features/auth/cubit/auth_cubit.dart';
import 'package:ama_capstone_project_01/features/chats/cubit/chat_cubit.dart';
import 'package:ama_capstone_project_01/features/feed/cubit/feed_cubit.dart';
import 'package:ama_capstone_project_01/features/registrar/cubit/registrar_cubit.dart';
import 'package:ama_capstone_project_01/features/schedule/cubit/schedule_cubit.dart';
import 'package:ama_capstone_project_01/local_ai/cubit/local_ai_state.dart';
import 'package:ama_capstone_project_01/local_ai/services/local_ai_service.dart';
import 'package:ama_capstone_project_01/navigation/cubit/role_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocalAiCubit extends Cubit<LocalAiState> {
  final LocalAiService _service;

  LocalAiCubit({LocalAiService? service})
    : _service = service ?? LocalAiService(),
      super(const LocalAiState());

  T? _tryRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void syncRoleDefaults(String roleName) {
    final defaults = LocalAiService.defaultPromptsForRole(roleName);
    if (state.messages.isEmpty) {
      emit(state.copyWith(quickSuggestions: defaults));
    }
  }

  void clearConversation({String roleName = 'student'}) {
    emit(
      LocalAiState(
        messages: const [],
        quickSuggestions: LocalAiService.defaultPromptsForRole(roleName),
        isThinking: false,
        memory: const AiConversationMemory(),
      ),
    );
  }

  Future<void> sendMessage({
    required String prompt,
    required AiCampusContext context,
  }) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;
    final recentConversation = state.messages;

    final userTurn = AiChatTurn(
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );

    emit(
      state.copyWith(messages: [...state.messages, userTurn], isThinking: true),
    );

    await Future<void>.delayed(const Duration(milliseconds: 180));

    final result = await _service.generateHybridReply(
      prompt: trimmed,
      context: context,
      memory: state.memory,
      recentConversation: recentConversation,
    );

    final botTurn = AiChatTurn(
      text: result.reply,
      isUser: false,
      timestamp: DateTime.now(),
      suggestions: result.suggestions,
    );

    emit(
      state.copyWith(
        messages: [...state.messages, botTurn],
        quickSuggestions: result.suggestions.isNotEmpty
            ? result.suggestions
            : state.quickSuggestions,
        isThinking: false,
        memory: result.updatedMemory,
      ),
    );
  }

  /// Builds [AiCampusContext] from live Cubits without crashing if a provider is unmounted.
  Future<void> askWithLiveCubits(
    BuildContext buildContext,
    String prompt, {
    AiChannelInfo? activeChannel,
  }) async {
    final authState = _tryRead<AuthCubit>(buildContext)?.state;
    final currentUser = authState is Authenticated ? authState.user : null;

    final roleEnum =
        _tryRead<RoleCubit>(buildContext)?.state ?? UserRole.student;
    final roleName = currentUser?.role.name ?? roleEnum.name;

    final scheduleState = _tryRead<ScheduleCubit>(buildContext)?.state;
    final feedState = _tryRead<FeedCubit>(buildContext)?.state;
    final chatState = _tryRead<ChatCubit>(buildContext)?.state;
    final registrarState = _tryRead<RegistrarCubit>(buildContext)?.state;

    final aiContext = AiCampusContext(
      userName: currentUser?.fullName ?? 'AMAU User',
      userRole: roleName,
      userIdOrUsn: currentUser?.usnOrEmployeeId ?? '',
      department: currentUser?.department ?? 'BSIT',
      courses: (scheduleState?.courses ?? const [])
          .map(
            (c) => AiCourseInfo(
              subjectCode: c.subjectCode,
              subjectTitle: c.subjectTitle,
              section: c.section,
              dayOfWeek: c.dayOfWeek,
              timeSlot: c.timeSlot,
              roomOrLink: c.roomOrLink,
              isOnCampus: c.isOnCampus,
              professorName: c.professorName,
              consultationHours: c.consultationHours,
              joinCode: c.joinCode,
              enrolledUsns: c.enrolledUsns,
            ),
          )
          .toList(),
      posts: (feedState?.posts ?? const [])
          .map(
            (p) => AiPostInfo(
              author: p.author,
              departmentTag: p.departmentTag,
              content: p.content,
              isOfficialAdvisory: p.isOfficialAdvisory,
              isAcknowledgedByMe: p.isAcknowledgedByMe,
              acknowledgedCount: p.acknowledgedCount,
              totalStudents: p.totalStudents,
              pollQuestion: p.poll?.question,
              pollTotalVotes: p.poll?.totalVotes ?? 0,
            ),
          )
          .toList(),
      channels: (chatState?.channels ?? const [])
          .map(
            (ch) => AiChannelInfo(
              id: ch.id,
              title: ch.title,
              subtitle: ch.subtitle,
              unreadCount: ch.unreadCount,
              recentMessages: ch.messages
                  .map((m) => '${m.senderName}: ${m.text}')
                  .toList(),
            ),
          )
          .toList(),
      requests: (registrarState?.requests ?? const [])
          .map(
            (r) => AiRequestInfo(
              referenceCode: r.referenceCode,
              studentName: r.studentName,
              studentUsn: r.studentUsn,
              program: r.program,
              documentType: r.documentType,
              statusLabel: r.status.name,
            ),
          )
          .toList(),
      populations: (registrarState?.populations ?? const [])
          .map(
            (pop) => AiProgramPopulationInfo(
              programCode: pop.programCode,
              programName: pop.programName,
              totalEnrolled: pop.totalEnrolled,
            ),
          )
          .toList(),
      totalCampusStudents: registrarState?.totalCampusStudents ?? 0,
      activeChannel: activeChannel,
    );

    await sendMessage(prompt: prompt, context: aiContext);
  }
}
