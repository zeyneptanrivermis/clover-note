import '../../domain/entities/invitation_entity.dart';

class InvitationModel extends InvitationEntity {
  const InvitationModel({
    required super.id,
    required super.repositoryId,
    required super.repositoryName,
    required super.invitedByName,
    super.invitedByAvatarUrl,
    required super.role,
    required super.status,
    required super.createdAt,
  });

  factory InvitationModel.fromJson(Map<String, dynamic> json) {
    return InvitationModel(
      id: json['id'] as String,
      repositoryId: json['repositoryId'] as String? ?? '',
      repositoryName: json['repositoryName'] as String? ?? '',
      invitedByName: json['invitedByName'] as String? ??
          json['inviterName'] as String? ??
          '',
      invitedByAvatarUrl: json['invitedByAvatarUrl'] as String? ??
          json['inviterAvatarUrl'] as String?,
      role: json['role'] as int? ?? 3,
      status: json['status'] as int? ?? 1,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  InvitationEntity toEntity() => InvitationEntity(
        id: id,
        repositoryId: repositoryId,
        repositoryName: repositoryName,
        invitedByName: invitedByName,
        invitedByAvatarUrl: invitedByAvatarUrl,
        role: role,
        status: status,
        createdAt: createdAt,
      );
}
