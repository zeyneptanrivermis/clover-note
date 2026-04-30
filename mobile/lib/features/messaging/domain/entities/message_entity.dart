import 'package:equatable/equatable.dart';

enum MessageType { 
  text, 
  sharedPost, 
  sharedNote, 
  sharedRepository, 
  system;

  String get name => toString().split('.').last;
}

class ReplyPreviewEntity extends Equatable {
  final String messageId;
  final String senderName;
  final String? content;
  final MessageType type;

  const ReplyPreviewEntity({
    required this.messageId,
    required this.senderName,
    this.content,
    required this.type,
  });

  @override
  List<Object?> get props => [messageId];
}

class MessageEntity extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final String? content;
  final MessageType type;
  final String? sharedReferenceId;
  final ReplyPreviewEntity? replyTo;
  final DateTime sentAt;
  final DateTime? editedAt;
  final bool isDeleted;
  final bool isRead;

  const MessageEntity({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    this.content,
    required this.type,
    this.sharedReferenceId,
    this.replyTo,
    required this.sentAt,
    this.editedAt,
    this.isDeleted = false,
    required this.isRead,
  });

  @override
  List<Object?> get props => [id, conversationId, senderId, sentAt, editedAt, content, isDeleted];
}
