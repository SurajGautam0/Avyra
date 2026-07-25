import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/widgets/chat_input_bar.dart';
import '../../../core/services/socket_service.dart';
import 'chat_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _isAiMode = true;

  final List<String> _suggestions = [
    'Check my SOP eligibility',
    'Visa requirements for Australia',
    'Scholarships for CS master\'s',
    'Calculate admission chances',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(chatProvider.notifier).setCurrentUserId('current-user');
      ref.read(chatProvider.notifier).loadConversations('current-user');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    ref.read(chatProvider.notifier).sendMessage('ai-conversation', text.trim());
    _controller.clear();
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final socket = ref.watch(socketServiceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          _ChatHeader(
            isAiMode: _isAiMode,
            onModeToggle: (val) => setState(() => _isAiMode = val),
            unreadCount: chatState.conversations.fold<int>(0, (sum, c) => sum + c.unreadCount),
          ),
          _buildSuggestionBar(),
          Expanded(
            child: chatState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    itemCount: chatState.conversations.length + chatState.messages.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        if (chatState.conversations.isNotEmpty && _isAiMode) return const SizedBox();
                        return const _DateSeparator(label: 'Today');
                      }
                      final mi = index - 1;
                      if (mi < chatState.messages.length) {
                        final msg = chatState.messages[mi];
                        final isMe = msg.senderId == chatState.currentUserId;
                        return _MessageTile(
                          message: _Message(
                            text: msg.text,
                            isMe: isMe,
                            time: msg.createdAt.isNotEmpty ? msg.createdAt.substring(11, 16) : '',
                          ),
                          isAiMode: _isAiMode,
                        );
                      }
                      return const SizedBox();
                    },
                  ),
          ),
          ChatInputBar(
            controller: _controller,
            hintText: _isAiMode ? 'Ask Avyra AI Counselor...' : 'Message consultant...',
            onSend: () => _sendMessage(_controller.text),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionBar() {
    return Container(
      height: 44,
      color: Colors.white,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          return GestureDetector(
            onTap: () => _sendMessage(_suggestions[i]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE0E7FF)),
              ),
              child: Text(
                _suggestions[i],
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF4F46E5),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  final bool isAiMode;
  final ValueChanged<bool> onModeToggle;
  final int unreadCount;

  const _ChatHeader({
    required this.isAiMode,
    required this.onModeToggle,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: isAiMode
                      ? const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF2563EB)])
                      : const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF6366F1)]),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    isAiMode ? Icons.auto_awesome_rounded : Icons.person_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAiMode ? 'Avyra AI Counselor' : 'Consultant Chat',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      isAiMode ? 'AI · Online' : '${unreadCount > 0 ? "$unreadCount unread" : "Online"}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => onModeToggle(!isAiMode),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isAiMode ? const Color(0xFFF5F3FF) : const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isAiMode ? const Color(0xFFE9D5FF) : const Color(0xFFC7D2FE),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAiMode ? Icons.person_outline : Icons.auto_awesome_rounded,
                        size: 13,
                        color: isAiMode ? const Color(0xFF7C3AED) : const Color(0xFF4F46E5),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isAiMode ? 'Human' : 'AI',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isAiMode ? const Color(0xFF7C3AED) : const Color(0xFF4F46E5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateSeparator extends StatelessWidget {
  final String label;
  const _DateSeparator({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  final _Message message;
  final bool isAiMode;

  const _MessageTile({required this.message, required this.isAiMode});

  @override
  Widget build(BuildContext context) {
    return _TextBubble(message: message, isAiMode: isAiMode);
  }
}

class _TextBubble extends StatelessWidget {
  final _Message message;
  final bool isAiMode;

  const _TextBubble({required this.message, required this.isAiMode});

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            Container(
              width: 28, height: 28,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isAiMode ? const Color(0xFFEEF2FF) : const Color(0xFFF5F3FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isAiMode ? Icons.auto_awesome_rounded : Icons.person_rounded,
                size: 14,
                color: isAiMode ? const Color(0xFF4F46E5) : const Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.72),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFF2563EB) : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: isMe ? null : Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Text(
                    message.text,
                    style: GoogleFonts.inter(fontSize: 14, color: isMe ? Colors.white : const Color(0xFF1F2937), height: 1.4),
                  ),
                ),
                if (message.time.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message.time, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF9CA3AF))),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.done_all_rounded, size: 12, color: Color(0xFF2563EB)),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (isMe) const SizedBox(width: 28),
        ],
      ),
    );
  }
}

class _Message {
  final String text;
  final bool isMe;
  final String time;
  const _Message({required this.text, required this.isMe, required this.time});
}
