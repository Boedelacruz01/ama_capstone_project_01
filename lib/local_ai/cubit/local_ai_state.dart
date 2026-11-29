import 'package:equatable/equatable.dart';
import '../services/local_ai_service.dart';

class LocalAiState extends Equatable {
  final List<AiChatTurn> messages;
  final List<String> quickSuggestions;
  final bool isThinking;
  final AiConversationMemory memory;

  const LocalAiState({
    this.messages = const [],
    this.quickSuggestions = const [
      'My daily campus briefing',
      'What is my schedule today?',
      'Any unread advisories?',
      'Check my Registrar docs',
    ],
    this.isThinking = false,
    this.memory = const AiConversationMemory(),
  });

  LocalAiState copyWith({
    List<AiChatTurn>? messages,
    List<String>? quickSuggestions,
    bool? isThinking,
    AiConversationMemory? memory,
  }) {
    return LocalAiState(
      messages: messages ?? this.messages,
      quickSuggestions: quickSuggestions ?? this.quickSuggestions,
      isThinking: isThinking ?? this.isThinking,
      memory: memory ?? this.memory,
    );
  }

  @override
  List<Object?> get props => [messages, quickSuggestions, isThinking, memory];
}