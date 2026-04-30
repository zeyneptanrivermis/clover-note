import '../../domain/entities/message_entity.dart';

class ReplyPreviewModel extends ReplyPreviewEntity {
  const ReplyPreviewModel({
    required super.messageId,
    required super.senderName,
    super.content,
    required super.type,
  });

  factory ReplyPreviewModel.fromJson(Map<String, dynamic> json) {
    return ReplyPreviewModel(
      messageId: json['messageId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? '',
      content: json['content']?.toString(),
      type: _parseType((json['type'] as num?)?.toInt() ?? 1),
    );
  }

  static MessageType _parseType(int v) {
    switch (v) {
      case 2: return MessageType.sharedPost;
      case 3: return MessageType.sharedNote;
      case 4: return MessageType.sharedRepository;
      case 5: return MessageType.system;
      default: return MessageType.text;
    }
  }
}

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.conversationId,
    required super.senderId,
    required super.senderName,
    super.senderAvatarUrl,
    super.content,
    required super.type,
    super.sharedReferenceId,
    super.replyTo,
    required super.sentAt,
    super.editedAt,
    super.isDeleted,
    required super.isRead,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final typeInt = (json['type'] as num?)?.toInt() ?? 1;
    final type = ReplyPreviewModel._parseType(typeInt);

    ReplyPreviewEntity? replyTo;
    final replyValue = json['replyTo'];
    final replyJson = replyValue is Map
        ? Map<String, dynamic>.from(replyValue)
        : null;
    if (replyJson != null) {
      replyTo = ReplyPreviewModel.fromJson(replyJson);
    }

    return MessageModel(
      id: json['id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? '',
      senderAvatarUrl: json['senderAvatarUrl']?.toString(),
      content: json['isDeleted'] == true ? null : json['content']?.toString(),
      type: type,
      sharedReferenceId: json['sharedReferenceId']?.toString(),
      replyTo: replyTo,
      sentAt: DateTime.tryParse(json['sentAt']?.toString() ?? '') ?? DateTime.now(),
      editedAt: DateTime.tryParse(json['editedAt']?.toString() ?? ''),
      isDeleted: json['isDeleted'] == true,
      isRead: json['isRead'] == true,
    );
  }

  // Also handle SignalR real-time payloads (same shape)
  static MessageModel fromSignalR(Map<String, dynamic> json) => MessageModel.fromJson(json);
}
