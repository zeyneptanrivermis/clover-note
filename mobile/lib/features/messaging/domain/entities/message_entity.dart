import 'package:equatable/equatable.dart';

enum MessageAttachmentType { note, post }

class MessageEntity extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final String? text;
  final MessageAttachmentType? attachmentType;
  final String? attachmentId;
  final String? attachmentTitle;
  final String? attachmentThumb;
  final DateTime createdAt;
  final bool isRead;

  const MessageEntity({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    this.text,
    this.attachmentType,
    this.attachmentId,
    this.attachmentTitle,
    this.attachmentThumb,
    required this.createdAt,
    required this.isRead,
  });

  @override
  List<Object?> get props => [id, conversationId, senderId, createdAt];
}
