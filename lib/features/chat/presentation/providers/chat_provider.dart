import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart';
import '../../../../core/config/app_config.dart';
import '../../data/chat_message.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool connected;
  final String? activeGroupId;
  final ReplyToPreview? replyTo;

  const ChatState({
    this.messages = const [],
    this.connected = false,
    this.activeGroupId,
    this.replyTo,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? connected,
    String? activeGroupId,
    ReplyToPreview? replyTo,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      connected: connected ?? this.connected,
      activeGroupId: activeGroupId ?? this.activeGroupId,
      replyTo: replyTo,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  Socket? _socket;

  ChatNotifier() : super(const ChatState());

  void connect(String token, String userId, String groupId) {
    disconnect();

    final wsBase = AppConfig.baseUrl
        .replaceFirst('/api/v1', '')
        .replaceFirst('http://', 'ws://')
        .replaceFirst('https://', 'wss://');
    _socket = io(
      '$wsBase/chat',
      OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token})
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      state = state.copyWith(connected: true);
      _socket!.emit('joinGroup', {'groupId': groupId});
      _socket!.emit('getMessages', {'groupId': groupId, 'limit': 50});
    });

    _socket!.on('newMessage', (data) {
      final message = ChatMessage.fromJson(data as Map<String, dynamic>);
      state = state.copyWith(
        messages: [...state.messages, message],
        activeGroupId: groupId,
      );
    });

    _socket!.on('messages', (data) {
      final list = (data['messages'] as List<dynamic>)
          .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
          .toList();
      state = state.copyWith(messages: list, activeGroupId: groupId);
    });

    _socket!.on('messageDeleted', (data) {
      final msgId = data['messageId'] as String;
      final updated = state.messages.map((m) {
        if (m.id == msgId) {
          return ChatMessage(
            id: m.id,
            groupId: m.groupId,
            senderId: m.senderId,
            senderName: m.senderName,
            senderAvatarUrl: m.senderAvatarUrl,
            content: 'Pesan dihapus',
            type: m.type,
            fileUrl: m.fileUrl,
            fileName: m.fileName,
            replyToId: m.replyToId,
            replyToPreview: m.replyToPreview,
            createdAt: m.createdAt,
            isDeleted: true,
          );
        }
        return m;
      }).toList();
      state = state.copyWith(messages: updated);
    });

    _socket!.onDisconnect((_) {
      state = state.copyWith(connected: false);
    });

    _socket!.onConnectError((err) {
      state = state.copyWith(connected: false);
    });
  }

  void sendMessage(String content) {
    if (_socket == null || state.activeGroupId == null) return;
    if (content.trim().isEmpty) return;

    final replyToId = state.replyTo?.id;
    _socket!.emit('sendMessage', {
      'groupId': state.activeGroupId,
      'content': content.trim(),
      'type': 'text',
      if (replyToId != null) 'replyToId': replyToId,
    });
    state = state.copyWith(replyTo: null);
  }

  void deleteMessage(String groupId, String messageId) {
    _socket?.emit('deleteMessage', {'groupId': groupId, 'messageId': messageId});
  }

  void setReplyTo(ReplyToPreview? reply) {
    state = state.copyWith(replyTo: reply);
  }

  void disconnect() {
    if (_socket != null) {
      if (state.activeGroupId != null) {
        _socket!.emit('leaveGroup', {'groupId': state.activeGroupId});
      }
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
    state = const ChatState();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier();
});
