import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../navigation/cubit/role_cubit.dart';
import '../cubit/chat_cubit.dart';
import '../models/chat_models.dart';

class ChatRoomScreen extends StatefulWidget {
  final String channelId;
  final bool showAiPromptBanner;

  const ChatRoomScreen({
    super.key,
    required this.channelId,
    this.showAiPromptBanner = false,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoleCubit, UserRole>(
      builder: (context, role) {
        return BlocBuilder<ChatCubit, ChatState>(
          builder: (context, state) {
            final channelIndex = state.channels.indexWhere(
              (c) => c.id == widget.channelId,
            );
            if (channelIndex == -1) {
              return Scaffold(
                appBar: AppBar(
                  backgroundColor: AppColors.amaMaroon,
                  foregroundColor: Colors.white,
                  title: const Text('Chat channel'),
                ),
                body: const Center(
                  child: Text(
                    'This channel is unavailable or has been removed.',
                  ),
                ),
              );
            }
            final channel = state.channels[channelIndex];

            // Telegram-style Broadcast Rule: Only Faculty/Registrar can post in Broadcast channels
            final canPost =
                channel.type != ChannelType.broadcast ||
                role == UserRole.faculty ||
                role == UserRole.registrar;

            final visibleMessages = channel.messages.where((msg) {
              if (channel.type != ChannelType.classGroup ||
                  state.selectedTopic == 'All Topics') {
                return true;
              }
              return msg.topic == state.selectedTopic;
            }).toList();

            final hasSummary =
                state.summarizedChannelId == channel.id &&
                state.activeAiSummary != null;

            return Scaffold(
              appBar: AppBar(
                backgroundColor: AppColors.amaMaroon,
                foregroundColor: Colors.white,
                titleSpacing: 0,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      channel.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                actions: [
                  // On-Device AI Catch-Up Button
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextButton.icon(
                      onPressed: state.isSummarizingAi
                          ? null
                          : () async {
                              final shouldContinue = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text('Cloud AI summary'),
                                  content: const Text(
                                    'This sends the selected channel messages '
                                    'to Firebase AI to generate a summary. '
                                    'Continue?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, true),
                                      child: const Text('Continue'),
                                    ),
                                  ],
                                ),
                              );
                              if (shouldContinue == true && context.mounted) {
                                await context
                                    .read<ChatCubit>()
                                    .summarizeUnreadWithFirebaseAi(channel);
                              }
                            },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text(
                        'AI Summary',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      // 1. Topic Thread Filter Strip (Telegram Topics style for Class Groups)
                      if (channel.type == ChannelType.classGroup)
                        Container(
                          height: 48,
                          color: Colors.white,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            itemCount: channel.topics.length,
                            itemBuilder: (context, index) {
                              final topic = channel.topics[index];
                              final isSelected = state.selectedTopic == topic;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(
                                    topic == 'All Topics' ? topic : '# $topic',
                                  ),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  onSelected: (_) => context
                                      .read<ChatCubit>()
                                      .selectTopic(topic),
                                  selectedColor: AppColors.amaMaroonLight,
                                  backgroundColor: const Color(0xFFF0F2F5),
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.amaMaroon
                                        : Colors.black87,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(
                                      color: isSelected
                                          ? AppColors.amaMaroon
                                          : Colors.transparent,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                      if (state.dataError != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: Text(
                            state.dataError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),

                      // 2. Firebase AI Summary
                      if (state.isSummarizingAi ||
                          hasSummary ||
                          state.aiError != null)
                        Container(
                          margin: const EdgeInsets.fromLTRB(10, 8, 10, 2),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E5F5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(
                                0xFF7B1FA2,
                              ).withValues(alpha: 0.3),
                            ),
                          ),
                          child: state.aiError != null
                              ? Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        state.aiError!,
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : state.isSummarizingAi
                              ? const Row(
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF6A1B9A),
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Generating summary with Firebase AI...',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF4A148C),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.auto_awesome,
                                          size: 16,
                                          color: Color(0xFF6A1B9A),
                                        ),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            'Firebase AI Catch-Up Summary',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Color(0xFF4A148C),
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Cloud',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.successGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      state.activeAiSummary!,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        height: 1.4,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                        ),

                      // 3. Message Stream
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: visibleMessages.length,
                          itemBuilder: (context, index) {
                            final msg = visibleMessages[index];
                            return _MessageBubble(
                              message: msg,
                              showTopicBadge:
                                  channel.type == ChannelType.classGroup,
                            );
                          },
                        ),
                      ),

                      // 4. Role-Aware Input Composer (Read-Only Lock for Student in Broadcasts)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            top: BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                        ),
                        child: !canPost
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.campaign_outlined,
                                      size: 18,
                                      color: AppColors.amaMaroon,
                                    ),
                                    SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Broadcast Channel • Only verified faculty/staff can post',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _msgController,
                                      decoration: InputDecoration(
                                        hintText:
                                            channel.type ==
                                                ChannelType.broadcast
                                            ? 'Broadcast an official advisory...'
                                            : 'Message #${state.selectedTopic == 'All Topics' ? 'General' : state.selectedTopic}...',
                                        filled: true,
                                        fillColor: const Color(0xFFF0F2F5),
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 10,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            24,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CircleAvatar(
                                    backgroundColor: AppColors.amaMaroon,
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.send,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      onPressed: () async {
                                        final sent = await context
                                            .read<ChatCubit>()
                                            .sendMessage(
                                              channelId: channel.id,
                                              text: _msgController.text,
                                            );
                                        if (sent && mounted) {
                                          _msgController.clear();
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessageModel message;
  final bool showTopicBadge;

  const _MessageBubble({required this.message, required this.showTopicBadge});

  @override
  Widget build(BuildContext context) {
    final align = message.isMe
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final bubbleColor = message.isMe ? AppColors.amaMaroon : Colors.white;
    final textColor = message.isMe ? Colors.white : Colors.black87;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 520),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.04),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!message.isMe) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          message.senderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: AppColors.amaMaroon,
                          ),
                        ),
                      ),
                      if (message.isVerifiedStaff) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          size: 13,
                          color: AppColors.amaMaroon,
                        ),
                      ],
                      if (showTopicBadge) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F2F5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '# ${message.topic}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  message.text,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: textColor,
                  ),
                ),
                if (message.attachmentLabel != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: message.isMe
                          ? Colors.white.withValues(alpha: 0.16)
                          : const Color(0xFFF0F2F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.attach_file,
                          size: 16,
                          color: message.isMe
                              ? Colors.white
                              : AppColors.amaMaroon,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            message.attachmentLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: message.isMe
                                  ? Colors.white
                                  : AppColors.amaMaroon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    message.timestamp,
                    style: TextStyle(
                      fontSize: 10,
                      color: message.isMe ? Colors.white70 : Colors.grey[500],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
