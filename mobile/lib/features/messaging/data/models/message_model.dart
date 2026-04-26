import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.conversationId,
    required super.senderId,
    required super.senderName,
    super.senderAvatarUrl,
    super.text,
    super.attachmentType,
    super.attachmentId,
    super.attachmentTitle,
    super.attachmentThumb,
    required super.createdAt,
    required super.isRead,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    MessageAttachmentType? attachmentType;
    final typeStr = json['attachmentType']?.toString();
    if (typeStr == 'note') attachmentType = MessageAttachmentType.note;
    if (typeStr == 'post') attachmentType = MessageAttachmentType.post;

    return MessageModel(
      id: json['id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? '',
      senderAvatarUrl: json['senderAvatarUrl']?.toString(),
      text: json['text']?.toString(),
      attachmentType: attachmentType,
      attachmentId: json['attachmentId']?.toString(),
      attachmentTitle: json['attachmentTitle']?.toString(),
      attachmentThumb: json['attachmentThumb']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    if (text != null) 'text': text,
    if (attachmentType != null) 'attachmentType': attachmentType!.name,
    if (attachmentId != null) 'attachmentId': attachmentId,
    if (attachmentTitle != null) 'attachmentTitle': attachmentTitle,
    if (attachmentThumb != null) 'attachmentThumb': attachmentThumb,
  };
}
