class ChatMessage {
  final String id;
  final String groupId;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final String content;
  final String type;
  final DateTime createdAt;
  final bool isDeleted;
  final String? fileUrl;
  final String? fileName;
  final String? replyToId;
  final ReplyToPreview? replyToPreview;

  const ChatMessage({
    required this.id,
    required this.groupId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    required this.content,
    required this.type,
    required this.createdAt,
    this.isDeleted = false,
    this.fileUrl,
    this.fileName,
    this.replyToId,
    this.replyToPreview,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      senderAvatarUrl: json['senderAvatarUrl'] as String?,
      content: json['content'] as String,
      type: json['type'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isDeleted: json['isDeleted'] == true,
      fileUrl: json['fileUrl'] as String?,
      fileName: json['fileName'] as String?,
      replyToId: json['replyToId'] as String?,
      replyToPreview: json['replyToPreview'] != null
          ? ReplyToPreview.fromJson(json['replyToPreview'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ReplyToPreview {
  final String id;
  final String senderName;
  final String content;

  const ReplyToPreview({
    required this.id,
    required this.senderName,
    required this.content,
  });

  factory ReplyToPreview.fromJson(Map<String, dynamic> json) {
    return ReplyToPreview(
      id: json['id'] as String,
      senderName: json['senderName'] as String,
      content: json['content'] as String,
    );
  }
}
