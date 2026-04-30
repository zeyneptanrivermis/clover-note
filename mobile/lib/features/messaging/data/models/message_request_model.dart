import '../../domain/entities/message_request_entity.dart';

class MessageRequestModel extends MessageRequestEntity {
  const MessageRequestModel({
    required super.id,
    required super.conversationId,
    required super.senderId,
    required super.senderName,
    super.senderAvatarUrl,
    required super.sentAt,
    super.previewContent,
  });

  factory MessageRequestModel.fromJson(Map<String, dynamic> json) {
    return MessageRequestModel(
      id: json['id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? '',
      senderAvatarUrl: json['senderAvatarUrl']?.toString(),
      sentAt: DateTime.tryParse(json['sentAt']?.toString() ?? '') ?? DateTime.now(),
      previewContent: json['previewContent']?.toString(),
    );
  }
}
