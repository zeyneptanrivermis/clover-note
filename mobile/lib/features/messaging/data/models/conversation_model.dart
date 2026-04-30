import '../../domain/entities/conversation_entity.dart';

class ParticipantModel extends ParticipantEntity {
  const ParticipantModel({
    required super.userId,
    required super.name,
    super.avatarUrl,
    required super.role,
    required super.isActive,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      userId: json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString(),
      role: json['role']?.toString() ?? 'member',
      isActive: json['isActive'] == true,
    );
  }
}

class ConversationModel extends ConversationEntity {
  const ConversationModel({
    required super.id,
    required super.type,
    super.name,
    super.avatarUrl,
    super.isSubscriptionRequired,
    required super.createdAt,
    super.lastMessageAt,
    super.lastMessage,
    required super.unreadCount,
    required super.participants,
    super.requestStatus,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final typeInt = json['type'] as int? ?? 1;
    final type = typeInt == 2 ? ConvType.group : ConvType.direct;

    final participantsList = (json['participants'] as List? ?? [])
        .map((p) => ParticipantModel.fromJson(p as Map<String, dynamic>))
        .toList();

    // Extract last message text from nested object
    String? lastMsg;
    final lastMsgObj = json['lastMessage'] as Map<String, dynamic>?;
    if (lastMsgObj != null) {
      lastMsg = lastMsgObj['content']?.toString() ??
          _messageTypeLabel(lastMsgObj['type'] as int? ?? 1);
    }

    // Parse request status
    MessageRequestStatus? requestStatus;
    final statusStr = json['requestStatus']?.toString();
    if (statusStr != null) {
      if (statusStr == '1' || statusStr.toLowerCase() == 'pending') {
        requestStatus = MessageRequestStatus.pending;
      } else if (statusStr == '2' || statusStr.toLowerCase() == 'accepted') {
        requestStatus = MessageRequestStatus.accepted;
      } else if (statusStr == '3' || statusStr.toLowerCase() == 'rejected') {
        requestStatus = MessageRequestStatus.rejected;
      }
    }

    return ConversationModel(
      id: json['id']?.toString() ?? '',
      type: type,
      name: json['name']?.toString(),
      avatarUrl: json['avatarUrl']?.toString(),
      isSubscriptionRequired: json['isSubscriptionRequired'] == true,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.tryParse(json['lastMessageAt'].toString())
          : null,
      lastMessage: lastMsg,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      participants: participantsList,
      requestStatus: requestStatus,
    );
  }

  static String _messageTypeLabel(int type) {
    switch (type) {
      case 2: return '📄 Not paylaşıldı';
      case 3: return '📝 Gönderi paylaşıldı';
      case 4: return '📁 Repo paylaşıldı';
      default: return '';
    }
  }
}
