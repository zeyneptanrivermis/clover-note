import 'package:equatable/equatable.dart';

enum ConvType { 
  direct, 
  group;

  String get name => toString().split('.').last;
}

enum MessageRequestStatus { 
  pending, 
  accepted, 
  rejected;

  String get name => toString().split('.').last;
}

class ParticipantEntity extends Equatable {
  final String userId;
  final String name;
  final String? avatarUrl;
  final String role;
  final bool isActive;

  const ParticipantEntity({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.role,
    required this.isActive,
  });

  @override
  List<Object?> get props => [userId];
}

class ConversationEntity extends Equatable {
  final String id;
  final ConvType type;
  final String? name;
  final String? avatarUrl;
  final bool isSubscriptionRequired;
  final DateTime createdAt;
  final DateTime? lastMessageAt;
  final String? lastMessage;
  final int unreadCount;
  final List<ParticipantEntity> participants;
  final MessageRequestStatus? requestStatus;

  const ConversationEntity({
    required this.id,
    required this.type,
    this.name,
    this.avatarUrl,
    this.isSubscriptionRequired = false,
    required this.createdAt,
    this.lastMessageAt,
    this.lastMessage,
    required this.unreadCount,
    required this.participants,
    this.requestStatus,
  });

  // Derived helpers for direct conversations and UI backward-compat
  String displayName(String currentUserId) {
    if (type == ConvType.group) return name ?? 'Grup';
    final other = _otherParticipant(currentUserId);
    return other?.name ?? name ?? '';
  }

  String? displayAvatar(String currentUserId) {
    if (type == ConvType.group) return avatarUrl;
    return _otherParticipant(currentUserId)?.avatarUrl;
  }

  String otherUserId(String currentUserId) =>
      _otherParticipant(currentUserId)?.userId ?? '';

  ParticipantEntity? _otherParticipant(String currentUserId) {
    try {
      return participants.firstWhere((p) => p.userId != currentUserId);
    } catch (_) {
      return null;
    }
  }

  bool get isPendingRequest => requestStatus == MessageRequestStatus.pending;

  @override
  List<Object?> get props => [id, unreadCount, lastMessageAt, requestStatus];
}
