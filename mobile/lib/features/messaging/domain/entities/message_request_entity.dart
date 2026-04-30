import 'package:equatable/equatable.dart';

class MessageRequestEntity extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final DateTime sentAt;
  final String? previewContent;

  const MessageRequestEntity({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    required this.sentAt,
    this.previewContent,
  });

  @override
  List<Object?> get props => [id];
}
