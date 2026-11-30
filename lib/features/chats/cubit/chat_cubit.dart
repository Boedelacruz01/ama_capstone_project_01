import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/firebase/firebase_ai_service.dart';
import '../data/chat_repository.dart';
import '../models/chat_models.dart';

class ChatState extends Equatable {
  final String
  selectedCategory; // 'All', 'Broadcasts', 'Class Groups', 'Direct'
  final String selectedTopic;
  final List<ChatChannelModel> channels;
  final bool isSummarizingAi;
  final String? activeAiSummary;
  final String? summarizedChannelId;
  final String? aiError;
  final String? dataError;

  const ChatState({
    this.selectedCategory = 'All',
    this.selectedTopic = 'All Topics',
    required this.channels,
    this.isSummarizingAi = false,
    this.activeAiSummary,
    this.summarizedChannelId,
    this.aiError,
    this.dataError,
  });

  ChatState copyWith({
    String? selectedCategory,
    String? selectedTopic,
    List<ChatChannelModel>? channels,
    bool? isSummarizingAi,
    String? activeAiSummary,
    String? summarizedChannelId,
    String? aiError,
    String? dataError,
    bool clearSummary = false,
    bool clearAiError = false,
    bool clearDataError = false,
  }) {
    return ChatState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedTopic: selectedTopic ?? this.selectedTopic,
      channels: channels ?? this.channels,
      isSummarizingAi: isSummarizingAi ?? this.isSummarizingAi,
      activeAiSummary: clearSummary
          ? null
          : (activeAiSummary ?? this.activeAiSummary),
      summarizedChannelId: clearSummary
          ? null
          : (summarizedChannelId ?? this.summarizedChannelId),
      aiError: clearAiError ? null : (aiError ?? this.aiError),
      dataError: clearDataError ? null : (dataError ?? this.dataError),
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
    aiError,
    dataError,
  ];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({FirebaseAiService? aiService, ChatRepository? repository})
    : _aiService = aiService ?? FirebaseAiService(),
      _repository = repository ?? ChatRepository(),
      super(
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

  final FirebaseAiService _aiService;
  final ChatRepository _repository;
  StreamSubscription<List<ChatChannelModel>>? _channelSubscription;

  void connectToFirestore() {
    unawaited(_channelSubscription?.cancel());
    _channelSubscription = _repository.watchChannels().listen(
      (channels) => emit(
        state.copyWith(
          channels: channels,
          clearDataError: true,
          clearSummary: true,
        ),
      ),
      onError: (Object error, StackTrace stackTrace) {
        emit(state.copyWith(dataError: error.toString()));
      },
    );
  }

  void disconnectFromFirestore() {
    unawaited(_channelSubscription?.cancel());
    _channelSubscription = null;
  }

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

  Future<ChatChannelModel> openOrCreateClassChannel({
    required String subjectCode,
    required String subjectTitle,
    required String section,
    required String instructorName,
  }) async {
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
      id: 'ch_${normalizedCode.toLowerCase()}_${section.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
      title: '$normalizedCode • $subjectTitle ($section)',
      subtitle: '$instructorName • Class Group',
      type: ChannelType.classGroup,
      unreadCount: 0,
      topics: const ['All Topics', 'General', 'Meeting Links', 'Assignments'],
      messages: const [],
    );

    await _repository.createClassChannel(
      id: newChannel.id,
      title: newChannel.title,
      subtitle: newChannel.subtitle,
      topics: newChannel.topics,
    );
    emit(
      state.copyWith(
        channels: [newChannel, ...state.channels],
        selectedCategory: 'All',
        selectedTopic: 'All Topics',
        clearSummary: true,
        clearDataError: true,
      ),
    );

    return newChannel;
  }

  void selectTopic(String topic) {
    emit(state.copyWith(selectedTopic: topic));
  }

  Future<bool> sendMessage({
    required String channelId,
    required String text,
    String? attachmentLabel,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    final activeTopic = state.selectedTopic == 'All Topics'
        ? 'General'
        : state.selectedTopic;
    try {
      await _repository.sendMessage(
        channelId: channelId,
        text: trimmed,
        topic: activeTopic,
        attachmentLabel: attachmentLabel,
      );
      emit(state.copyWith(clearDataError: true));
      return true;
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          dataError: error.message ?? 'Could not send the message.',
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(dataError: error.message));
    }
    return false;
  }

  Future<bool> forwardPostToChannel({
    required String channelId,
    required String postAuthor,
    required String postDepartmentTag,
    required String postContent,
  }) async {
    try {
      await _repository.sendMessage(
        channelId: channelId,
        text: 'Forwarded from $postAuthor:\n"$postContent"',
        topic: 'General',
        attachmentLabel: 'Campus Feed • $postDepartmentTag',
      );
      emit(state.copyWith(clearDataError: true));
      return true;
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          dataError: error.message ?? 'Could not forward the post.',
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(dataError: error.message));
    }
    return false;
  }

  Future<void> summarizeUnreadWithFirebaseAi(ChatChannelModel channel) async {
    emit(
      state.copyWith(
        isSummarizingAi: true,
        summarizedChannelId: channel.id,
        clearAiError: true,
      ),
    );

    try {
      final summary = await _aiService.summarizeMessages(
        channelTitle: channel.title,
        messages: channel.messages
            .map((message) => '${message.senderName}: ${message.text}')
            .toList(),
      );
      emit(
        state.copyWith(
          isSummarizingAi: false,
          activeAiSummary: summary,
          summarizedChannelId: channel.id,
        ),
      );
    } on FirebaseAIException catch (error) {
      emit(state.copyWith(isSummarizingAi: false, aiError: error.message));
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          isSummarizingAi: false,
          aiError: error.message ?? 'Firebase AI request failed.',
        ),
      );
    } on ArgumentError catch (error) {
      emit(
        state.copyWith(
          isSummarizingAi: false,
          aiError: error.message.toString(),
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(isSummarizingAi: false, aiError: error.message));
    }
  }

  @override
  Future<void> close() async {
    await _channelSubscription?.cancel();
    return super.close();
  }
}
