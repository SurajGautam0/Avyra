import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/socket_service.dart';

class NotificationItem {
  final String id;
  final String type;
  final String title;
  final String body;
  final bool read;
  final String createdAt;
  final Map<String, dynamic> data;

  const NotificationItem({
    this.id = '',
    this.type = '',
    this.title = '',
    this.body = '',
    this.read = false,
    this.createdAt = '',
    this.data = const {},
  });

  factory NotificationItem.fromMap(Map<String, dynamic> m) => NotificationItem(
    id: m['id'] as String? ?? '',
    type: m['type'] as String? ?? '',
    title: m['title'] as String? ?? '',
    body: m['body'] as String? ?? '',
    read: m['read'] as bool? ?? false,
    createdAt: m['createdAt'] as String? ?? '',
    data: (m['data'] as Map<String, dynamic>?) ?? {},
  );

  NotificationItem copyWith({bool? read}) => NotificationItem(
    id: id, type: type, title: title, body: body,
    read: read ?? this.read, createdAt: createdAt, data: data,
  );
}

class NotificationState {
  final List<NotificationItem> notifications;
  final int unreadCount;
  final bool isLoading;

  const NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
  });

  NotificationState copyWith({
    List<NotificationItem>? notifications,
    int? unreadCount,
    bool? isLoading,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final ApiService _api;
  final SocketService _socket;
  String? _userId;

  NotificationNotifier(this._api, this._socket) : super(const NotificationState()) {
    _socket.on('notification:new', _onNewNotification);
    _socket.on('notifications:list', _onList);
    _socket.on('notifications:updated', _onUpdated);
    _socket.on('notifications:all-read', _onAllRead);
  }

  void init(String userId) {
    _userId = userId;
    _socket.emit('notifications:get', {'userId': userId});
  }

  void _onNewNotification(dynamic data) {
    final n = NotificationItem.fromMap(data as Map<String, dynamic>);
    state = state.copyWith(
      notifications: [n, ...state.notifications],
      unreadCount: state.unreadCount + 1,
    );
  }

  void _onList(dynamic data) {
    final d = data as Map<String, dynamic>;
    final list = ((d['notifications'] as List<dynamic>?) ?? [])
        .map((n) => NotificationItem.fromMap(n as Map<String, dynamic>)).toList();
    state = state.copyWith(
      notifications: list,
      unreadCount: list.where((n) => !n.read).length,
      isLoading: false,
    );
  }

  void _onUpdated(dynamic data) {
    final d = data as Map<String, dynamic>;
    final id = d['id'] as String?;
    final read = d['read'] as bool?;
    if (id != null && read != null) {
      state = state.copyWith(
        notifications: state.notifications.map((n) => n.id == id ? n.copyWith(read: read) : n).toList(),
        unreadCount: state.unreadCount - (read ? 1 : 0),
      );
    }
  }

  void _onAllRead(dynamic data) {
    state = state.copyWith(
      notifications: state.notifications.map((n) => n.copyWith(read: true)).toList(),
      unreadCount: 0,
    );
  }

  void markRead(String notificationId) {
    _socket.emit('notifications:mark-read', {'notificationId': notificationId});
  }

  void markAllRead() {
    if (_userId != null) {
      _socket.emit('notifications:mark-all-read', {'userId': _userId});
    }
  }

  @override
  void dispose() {
    _socket.off('notification:new');
    _socket.off('notifications:list');
    _socket.off('notifications:updated');
    _socket.off('notifications:all-read');
    super.dispose();
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  final api = ref.watch(apiServiceProvider);
  final socket = ref.watch(socketServiceProvider);
  return NotificationNotifier(api, socket);
});
