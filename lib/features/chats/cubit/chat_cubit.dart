import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../../auth/models/app_user_model.dart';
import '../models/chat_models.dart';

class ChatState extends Equatable {
  final String selectedCategory; // 'All', 'Broadcasts', 'Class Groups', 'Direct'
  final String selectedTopic;
  final List<ChatChannelModel> channels;
  final bool isSummarizingAi;
  final String? activeAiSummary;
  final String? summarizedChannelId;

  const ChatState({
    this.selectedCategory = 'All',
    this.selectedTopic = 'All Topics',
    required this.channels,
    this.isSummarizingAi = false,
    this.activeAiSummary,
    this.summarizedChannelId,
  });

  ChatState copyWith({
    String? selectedCategory,
    String? selectedTopic,
    List<ChatChannelModel>? channels,
    bool? isSummarizingAi,
    String? activeAiSummary,
    String? summarizedChannelId,
    bool clearSummary = false,
  }) {
    return ChatState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedTopic: selectedTopic ?? this.selectedTopic,
      channels: channels ?? this.channels,
      isSummarizingAi: isSummarizingAi ?? this.isSummarizingAi,
      activeAiSummary:
          clearSummary ? null : (activeAiSummary ?? this.activeAiSummary),
      summarizedChannelId: clearSummary
          ? null
          : (summarizedChannelId ?? this.summarizedChannelId),
    );
  }

  @override
  List<Object?> get props => [
        selectedCategory,
        selectedTopic,
        channels,
        isSummarizingAi,
        activeAiSummary,
        summarizedChannelId,
      ];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit()
      : super(
          const ChatState(
            channels: [
              ChatChannelModel(
                id: 'ch_registrar_broadcast',
                title: 'AMAU Cavite Registrar Advisories',
                subtitle: 'Official Broadcast • 1,240 Subscribers',
                type: ChannelType.broadcast,
                unreadCount: 2,
                topics: ['General'],
                messages: [
                  ChatMessageModel(
                    id: 'm1',
                    senderName: 'Office of the Registrar',
                    senderRole: 'Registrar Admin',
                    isVerifiedStaff: true,
                    topic: 'General',
                    text:
                        'Midterm Exam Permit claiming is open from 8:00 AM to 5:00 PM at Window 1 & 2. Bring your validated school ID.',
                    timestamp: '08:15 AM',
                  ),
                  ChatMessageModel(
                    id: 'm2',
                    senderName: 'Office of the Registrar',
                    senderRole: 'Registrar Admin',
                    isVerifiedStaff: true,
                    topic: 'General',
                    text:
                        'Reminder: Online requests for Certificate of Enrollment and TOR can be tracked directly under the Registrar tab.',
                    timestamp: '09:30 AM',
                  ),
                ],
              ),
              ChatChannelModel(
                id: 'ch_it3201',
                title: 'IT3201 • Mobile App Dev (BSIT 3A)',
                subtitle: 'Engr. Mark Santos • 48 Members',
                type: ChannelType.classGroup,
                unreadCount: 14,
                topics: ['All Topics', 'General', 'Meeting Links', 'Assignments'],
                messages: [
                  ChatMessageModel(
                    id: 'm3',
                    senderName: 'Engr. Mark Santos',
                    senderRole: 'CCS Faculty',
                    isVerifiedStaff: true,
                    topic: 'Meeting Links',
                    text:
                        'Virtual class link for tomorrow’s synchronous lab session (9:00 AM - 12:00 PM). Attendance will be checked via USN.',
                    timestamp: 'Yesterday',
                    attachmentLabel: 'Virtual_Lab_Room_IT3201.link',
                  ),
                  ChatMessageModel(
                    id: 'm4',
                    senderName: 'Engr. Mark Santos',
                    senderRole: 'CCS Faculty',
                    isVerifiedStaff: true,
                    topic: 'Assignments',
                    text:
                        'Submit your Flutter Cubit state-management wireframe PDF before Friday 11:59 PM.',
                    timestamp: 'Yesterday',
                    attachmentLabel: 'Lab_Activity_04_Rubric.pdf',
                  ),
                  ChatMessageModel(
                    id: 'm5',
                    senderName: 'Sarah Delos Reyes',
                    senderRole: 'BSIT 3A',
                    topic: 'General',
                    text:
                        'Sir, should we include the offline SQLite cache diagram in the same PDF?',
                    timestamp: '10:02 AM',
                  ),
                  ChatMessageModel(
                    id: 'm6',
                    senderName: 'Engr. Mark Santos',
                    senderRole: 'CCS Faculty',
                    isVerifiedStaff: true,
                    topic: 'General',
                    text:
                        'Yes, put both the Cubit flow and local cache schema in one file.',
                    timestamp: '10:05 AM',
                  ),
                ],
              ),
              ChatChannelModel(
                id: 'ch_ccs_broadcast',
                title: 'CCS Department Channel',
                subtitle: 'Dean’s Office • BSIT / BSCS / BSCpE',
                type: ChannelType.broadcast,
                unreadCount: 1,
                topics: ['General'],
                messages: [
                  ChatMessageModel(
                    id: 'm7',
                    senderName: "Dean's Office (CCS)",
                    senderRole: 'Department Head',
                    isVerifiedStaff: true,
                    topic: 'General',
                    text:
                        'Capstone Title Defense schedules for 3rd Year CCS students will be posted this Friday.',
                    timestamp: 'Yesterday',
                  ),
                ],
              ),
              ChatChannelModel(
                id: 'ch_direct_santos',
                title: 'Engr. Mark Santos',
                subtitle: 'CCS Faculty • Consultation Thread',
                type: ChannelType.direct,
                unreadCount: 0,
                topics: ['General'],
                messages: [
                  ChatMessageModel(
                    id: 'm8',
                    senderName: 'Engr. Mark Santos',
                    senderRole: 'CCS Faculty',
                    isVerifiedStaff: true,
                    topic: 'General',
                    text:
                        'Your capstone proposal title looks solid. Drop by the Faculty Room on Thursday at 1:30 PM so I can sign your routing form.',
                    timestamp: 'Mon',
                  ),
                ],
              ),
            ],
          ),
        );

  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }

  void openChannel(String channelId) {
    final updated = state.channels.map((ch) {
      if (ch.id == channelId) {
        return ch.copyWith(unreadCount: 0);
      }
      return ch;
    }).toList();

    emit(
      state.copyWith(
        channels: updated,
        selectedTopic: 'All Topics',
        clearSummary: true,
      ),
    );
  }

  ChatChannelModel openOrCreateClassChannel({
    required String subjectCode,
    required String subjectTitle,
    required String section,
    required String instructorName,
  }) {
    final normalizedCode = subjectCode.trim().toUpperCase();

    // 1. Check if a class group channel already exists for this subject code
    final existingIndex = state.channels.indexWhere(
      (ch) =>
          ch.type == ChannelType.classGroup &&
          ch.title.toUpperCase().contains(normalizedCode),
    );

    if (existingIndex != -1) {
      final existing = state.channels[existingIndex];
      openChannel(existing.id);
      return existing.copyWith(unreadCount: 0);
    }

    // 2. Otherwise, create a new class group channel on the fly (e.g., IT3204)
    final newChannel = ChatChannelModel(
      id: 'ch_${normalizedCode.toLowerCase()}',
      title: '$normalizedCode • $subjectTitle ($section)',
      subtitle: '$instructorName • Class Group',
      type: ChannelType.classGroup,
      unreadCount: 0,
      topics: const ['All Topics', 'General', 'Meeting Links', 'Assignments'],
      messages: [
        ChatMessageModel(
          id: 'welcome_${normalizedCode.toLowerCase()}',
          senderName: instructorName,
          senderRole: 'CCS Faculty',
          isVerifiedStaff: true,
          topic: 'General',
          text:
              'Welcome to the official $normalizedCode ($section) class channel. Announcements, lab links, and requirements will be posted here.',
          timestamp: 'Today',
        ),
      ],
    );

    emit(
      state.copyWith(
        channels: [newChannel, ...state.channels],
        selectedCategory: 'All',
        selectedTopic: 'All Topics',
        clearSummary: true,
      ),
    );

    return newChannel;
  }

  void selectTopic(String topic) {
    emit(state.copyWith(selectedTopic: topic));
  }

  void sendMessage({
    required String channelId,
    required String text,
    required UserRole currentRole,
    String? attachmentLabel,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final senderInfo = switch (currentRole) {
      UserRole.student => ('Juan Dela Cruz (You)', 'BSIT 3A • Student', false),
      UserRole.faculty => ('Engr. Mark Santos (You)', 'CCS Faculty', true),
      UserRole.registrar => ('Office of the Registrar', 'Registrar Admin', true),
    };

    final activeTopic =
        state.selectedTopic == 'All Topics' ? 'General' : state.selectedTopic;

    final newMsg = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderName: senderInfo.$1,
      senderRole: senderInfo.$2,
      isVerifiedStaff: senderInfo.$3,
      topic: activeTopic,
      text: trimmed,
      timestamp: 'Just now',
      isMe: true,
      attachmentLabel: attachmentLabel,
    );

    final updatedChannels = state.channels.map((ch) {
      if (ch.id == channelId) {
        return ch.copyWith(messages: [...ch.messages, newMsg]);
      }
      return ch;
    }).toList();

    emit(state.copyWith(channels: updatedChannels));
  }

  void forwardPostToChannel({
    required String channelId,
    required AppUserModel sender,
    required String postAuthor,
    required String postDepartmentTag,
    required String postContent,
  }) {
    final isStaff =
        sender.role == UserRole.faculty || sender.role == UserRole.registrar;

    final newMsg = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderName: '${sender.fullName} (You)',
      senderRole: sender.sectionOrTitle,
      isVerifiedStaff: isStaff,
      topic: 'General',
      text: 'Forwarded from $postAuthor:\n"$postContent"',
      timestamp: 'Just now',
      isMe: true,
      attachmentLabel: 'Campus Feed • $postDepartmentTag',
    );

    final updatedChannels = state.channels.map((ch) {
      if (ch.id == channelId) {
        return ch.copyWith(messages: [...ch.messages, newMsg]);
      }
      return ch;
    }).toList();

    emit(state.copyWith(channels: updatedChannels));
  }

  // On-Device Local AI Unread Thread Catch-Up
  Future<void> summarizeUnreadWithLocalAi(ChatChannelModel channel) async {
    emit(
      state.copyWith(
        isSummarizingAi: true,
        summarizedChannelId: channel.id,
      ),
    );

    // Simulates local SLM token generation on-device
    await Future.delayed(const Duration(milliseconds: 650));

    final summaryText = channel.id == 'ch_it3201'
        ? '• Lab Mode: Tomorrow’s IT3201 lab is Virtual (9:00 AM – 12:00 PM) with USN attendance.\n'
            '• Deadline: Submit Lab Activity 04 (Cubit wireframe + SQLite cache schema) in one PDF by Friday 11:59 PM.\n'
            '• Action Needed: Check the Meeting Links topic before class.'
        : channel.id == 'ch_registrar_broadcast'
            ? '• Exam Permits: Claiming is open 8:00 AM – 5:00 PM at Window 1 & 2 (bring validated ID).\n'
                '• Document Requests: Track Certificate of Enrollment and TOR status in the Registrar tab.'
            : '• Key Takeaway: ${channel.messages.last.text}';

    emit(
      state.copyWith(
        isSummarizingAi: false,
        activeAiSummary: summaryText,
        summarizedChannelId: channel.id,
      ),
    );
  }
}