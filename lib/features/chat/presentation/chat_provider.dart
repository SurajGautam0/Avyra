import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/socket_service.dart';

class ChatMessage {
  final String id;
  final String conversationId;
  final String text;
  final String senderId;
  final String senderName;
  final String receiverId;
  final bool read;
  final String createdAt;

  const ChatMessage({
    this.id = '',
    this.conversationId = '',
    this.text = '',
    this.senderId = '',
    this.senderName = '',
    this.receiverId = '',
    this.read = false,
    this.createdAt = '',
  });

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
    id: m['id'] as String? ?? '',
    conversationId: m['conversationId'] as String? ?? '',
    text: m['text'] as String? ?? '',
    senderId: m['senderId'] as String? ?? '',
    senderName: m['senderName'] as String? ?? '',
    receiverId: m['receiverId'] as String? ?? '',
    read: m['read'] as bool? ?? false,
    createdAt: m['createdAt'] as String? ?? '',
  );

  bool get isMe => false; // set dynamically
}

class Conversation {
  final String id;
  final Map<String, dynamic>? otherUser;
  final String lastMessage;
  final String lastSenderId;
  final int unreadCount;

  const Conversation({
    this.id = '',
    this.otherUser,
    this.lastMessage = '',
    this.lastSenderId = '',
    this.unreadCount = 0,
  });

  factory Conversation.fromMap(Map<String, dynamic> m) => Conversation(
    id: m['id'] as String? ?? '',
    otherUser: m['otherUser'] as Map<String, dynamic>?,
    lastMessage: m['lastMessage'] as String? ?? '',
    lastSenderId: m['lastSenderId'] as String? ?? '',
    unreadCount: m['unreadCount'] as int? ?? 0,
  );
}

class ChatState {
  final List<Conversation> conversations;
  final List<ChatMessage> messages;
  final String? currentConversationId;
  final String currentUserId;
  final bool isLoading;
  final String? error;

  const ChatState({
    this.conversations = const [],
    this.messages = const [],
    this.currentConversationId,
    this.currentUserId = '',
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<Conversation>? conversations,
    List<ChatMessage>? messages,
    String? currentConversationId,
    String? currentUserId,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      currentConversationId: currentConversationId ?? this.currentConversationId,
      currentUserId: currentUserId ?? this.currentUserId,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ApiService _api;
  final SocketService _socket;

  ChatNotifier(this._api, this._socket) : super(const ChatState()) {
    _socket.on('chat:message', _onMessage);
    _socket.on('chat:history', _onHistory);
    _socket.on('chat:conversations', _onConversations);
    _socket.on('chat:error', (data) {
      state = state.copyWith(error: data['error'] as String?);
    });
  }

  void setCurrentUserId(String id) {
    state = state.copyWith(currentUserId: id);
    _socket.emit('chat:join', {'userId': id});
  }

  void _onMessage(dynamic data) {
    final msg = ChatMessage.fromMap(data as Map<String, dynamic>);
    if (msg.conversationId == state.currentConversationId) {
      state = state.copyWith(messages: [...state.messages, msg]);
    }
    _refreshConversations();
  }

  void _onHistory(dynamic data) {
    final d = data as Map<String, dynamic>;
    final msgs = ((d['messages'] as List<dynamic>?) ?? [])
        .map((m) => ChatMessage.fromMap(m as Map<String, dynamic>)).toList();
    state = state.copyWith(messages: msgs, isLoading: false);
  }

  void _onConversations(dynamic data) {
    final d = data as Map<String, dynamic>;
    final convs = ((d['conversations'] as List<dynamic>?) ?? [])
        .map((c) => Conversation.fromMap(c as Map<String, dynamic>)).toList();
    state = state.copyWith(conversations: convs);
  }

  Future<void> loadConversations(String userId) async {
    state = state.copyWith(currentUserId: userId);
    _socket.emit('chat:conversations', {'userId': userId});
  }

  Future<void> loadMessages(String conversationId) async {
    state = state.copyWith(currentConversationId: conversationId, isLoading: true);
    _socket.emit('chat:history', {'conversationId': conversationId});
    _socket.emit('chat:mark-read', {'conversationId': conversationId, 'userId': state.currentUserId});
  }

  Future<String> startOrGetConversation(String receiverId, {String? initialText}) async {
    final data = await _api.startConversation(receiverId, initialText: initialText);
    final conv = data['conversation'] as Map<String, dynamic>;
    final convId = conv['id'] as String;
    _socket.emit('chat:join', {'userId': state.currentUserId, 'conversationId': convId});
    await loadMessages(convId);
    await _refreshConversations();
    return convId;
  }

  Future<void> sendMessage(String conversationId, String text) async {
    final userId = state.currentUserId;
    final conv = state.conversations.where((c) => c.id == conversationId).firstOrNull;
    final receiverId = conv?.otherUser?['id'] as String? ?? '';

    _socket.emit('chat:send', {
      'conversationId': conversationId,
      'text': text,
      'senderId': userId,
      'senderName': 'User',
      'receiverId': receiverId,
    });
  }

  Future<void> _refreshConversations() async {
    if (state.currentUserId.isNotEmpty) {
      _socket.emit('chat:conversations', {'userId': state.currentUserId});
    }
  }

  @override
  void dispose() {
    _socket.off('chat:message');
    _socket.off('chat:history');
    _socket.off('chat:conversations');
    super.dispose();
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final api = ref.watch(apiServiceProvider);
  final socket = ref.watch(socketServiceProvider);
  return ChatNotifier(api, socket);
});
